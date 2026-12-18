;;; user-defined.el --- cc custom functions -*- lexical-binding: t; -*-
;; /modules/lang/cc/user-defined.el
;; Loaded by estart.el.
;;
;; Two jobs, deliberately kept apart:
;;   * eeq/clangd-start        -- start clangd via the lsp module entry
;;   * eeq/eglot-switch-header -- header <-> source (F4, C-c l .)
;;
;; The switcher dispatches between two ready-made mechanisms and adds
;; only what neither provides:
;;   * clangd's textDocument/switchSourceHeader when eglot manages the
;;     buffer -- eglot 1.26 ships no command for it, hence 10 lines of
;;     jsonrpc-request here;
;;   * the built-in ff-get-other-file (find-file.el) otherwise, driven
;;     by cc-other-file-alist / cc-search-directories as tuned in this
;;     module's config.el;
;;   * the dispatcher itself, including a "no counterpart" message
;;     that the built-in lacks (it would switch silently or create an
;;     empty buffer, depending on ff-always-try-to-create).
;;
;; eeq/eglot-ensure-with-server is defined by the time this file loads
;; (cc/config.el calls (eeq/load-module 'eglot-lsp) before estart.el); the
;; declare-function below only serves the byte-compiler.

;;; Code:

;;; Starting clangd

(declare-function eeq/eglot-ensure-with-server "config-eglot-lsp"
                  (server install-hint))

(defun eeq/clangd-start ()
  "Start Eglot with clangd for the current C-family buffer if it is installed."
  (eeq/eglot-ensure-with-server "clangd" "Install: sudo apt install clangd"))

;;; Header <-> source switcher

(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot--TextDocumentIdentifier "eglot")
(declare-function eglot-uri-to-path "eglot" (uri))
(declare-function jsonrpc-request "jsonrpc" (server method params &rest args))

(defun eeq/clangd-switch-source-header ()
  "clangd's counterpart path for the current file, or nil.
Nil when eglot is not running, the request fails, or clangd has no
better idea than the built-in heuristic."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (ignore-errors
      (let ((path (jsonrpc-request (eglot-current-server)
                                   :textDocument/switchSourceHeader
                                   (eglot--TextDocumentIdentifier))))
        (when (and (stringp path) (string-prefix-p "file://" path))
          (eglot-uri-to-path path))))))

(defun eeq/eglot-switch-header ()
  "Switch between the C/C++ header and its source file.
Prefer clangd's own switchSourceHeader (it knows the build layout);
otherwise fall back to the built-in `ff-get-other-file', which -- with
ff-always-try-to-create on (config.el) -- CREATES the missing
counterpart and lets auto-insert fill in its skeleton; the error
message only fires when even that has nowhere to go."
  (interactive)
  (if-let* ((path (eeq/clangd-switch-source-header)))
      (find-file path)
    (unless (buffer-file-name)
      (user-error "This buffer is not visiting a file"))
    (let ((buffer (current-buffer)))
      (ignore-errors (ff-get-other-file))
      (when (eq (current-buffer) buffer)
        (user-error "No matching header/source for %s" (buffer-file-name))))))

;;; New-file skeletons (auto-insert)

;; The dispatcher for the define-auto-insert wiring in config.el.
;; Template CONTENT lives in plain snippet files (snippets/c-mode/);
;; this only finds one by key and expands it.
(declare-function yas--all-templates "yasnippet" (tables))
(declare-function yas--get-snippet-tables "yasnippet" (&optional mode))
(declare-function yas--template-key "yasnippet" (template))
(declare-function yas--template-content "yasnippet" (template))
(declare-function yas-expand-snippet "yasnippet" (snippet &optional expand-env))

(defun eeq/cc-insert-snippet (key)
  "Expand the current major mode's snippet named KEY, no-op if none.
Used as the `define-auto-insert' action: the file's skeleton comes
from a plain template file under snippets/, never from lisp strings."
  (catch 'done
    (dolist (template (yas--all-templates
                       (yas--get-snippet-tables major-mode)))
      (when (equal key (yas--template-key template))
        (yas-expand-snippet (yas--template-content template))
        (throw 'done t)))))

(defun eeq/cc-insert-guard ()
  "auto-insert action for a fresh .h: the auto-named guard snippet."
  (eeq/cc-insert-snippet "guard"))

(defun eeq/cc-insert-wired-include ()
  "auto-insert action for a fresh .c/.cpp: include of the own header."
  (eeq/cc-insert-snippet "incw"))

;;; One-shot file pairs (C-c n): orchestration only

(defun eeq/cc--scaffold-pair (dir base header-ext source-ext
                              header-extra-keys source-extra-keys)
  "Create/open the pair DIR/BASE.HEADER-EXT and DIR/BASE.SOURCE-EXT.
Existing files open as-is, never overwritten.  Fresh ones get the
auto-insert skeleton (config.el), then the plain-file snippets named
in the EXTRA-KEYS are expanded on top -- the header after its
guard's content area, the source at the end.  Header lands in the
other window, the source in this one.  Pure orchestration: not a
single character of C/C++ content lives here, it all comes from the
snippet files through `eeq/cc-insert-snippet'."
  (let ((header (expand-file-name (concat base header-ext) dir))
        (source (expand-file-name (concat base source-ext) dir)))
    (make-directory dir t)
    (find-file-other-window header)
    (when (not (file-exists-p header))  ; fresh: add the extras
      (goto-char (point-min))
      (when (search-forward "#define" nil t)
        (forward-line 2))
      (dolist (key header-extra-keys)
        (eeq/cc-insert-snippet key)))
    (find-file source)
    (when (not (file-exists-p source))
      (goto-char (point-max))
      (dolist (key source-extra-keys)
        (eeq/cc-insert-snippet key)))
    source))

(defun eeq/c-new-module (name dir)
  "Create the C module pair DIR/NAME.h + DIR/NAME.c in one shot.
Fresh files get the auto-insert skeletons (guard, wired include);
existing ones open untouched.  Source opens in this window, header in
the other.  Bound to \\[eeq/c-new-module]."
  (interactive
   (list (read-string "Module name (file base, e.g. sensor): ")
         (read-directory-name "Directory: " default-directory default-directory t)))
  (message "Created: %s"
           (eeq/cc--scaffold-pair dir name ".h" ".c" nil nil)))

(defun eeq/cpp-new-class (name dir)
  "Create the C++ class pair DIR/NAME.h + DIR/NAME.cpp in one shot.
Fresh files get guard + class skeleton (NAME from the file base) and
the include + ctor/dtor definitions; existing ones open untouched.
Source opens in this window, header in the other.  Bound to
\\[eeq/cpp-new-class]."
  (interactive
   (list (read-string "Class name (file base, e.g. Motor): ")
         (read-directory-name "Directory: " default-directory default-directory t)))
  (message "Created: %s"
           (eeq/cc--scaffold-pair dir name ".h" ".cpp"
                                  '("class") '("cppdefs"))))

;;; user-defined.el ends here
