;;; user-defined.el --- cc custom functions -*- lexical-binding: t; -*-
;; /modules/lang/cc/user-defined.el
;; Loaded by estart.el.
;;
;; Three jobs, deliberately kept apart:
;;   * eeq/clangd-start        -- start clangd via the lsp module entry
;;   * eeq/eglot-switch-header -- header <-> source (F4, C-c l .)
;;   * eeq/c-new-module / eeq/cpp-new-class -- scaffold file pairs
;;     (C-c n m / C-c n c): header + source created with guard,
;;     wiring and class skeleton already in place.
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
(declare-function project-files "project" (project &optional dirs predicate))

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
Prefer clangd's own switchSourceHeader when eglot manages the buffer;
otherwise (no clangd, eglot not loaded or connected) fall back to
finding a same-named file in the directory, then in the project."
  (interactive)
  (if-let* ((path (eeq/clangd-switch-source-header)))
      (find-file path)
    (unless (buffer-file-name)
      (user-error "This buffer is not visiting a file"))
    (let ((buffer (current-buffer)))
      (ignore-errors (ff-get-other-file))
      (when (eq (current-buffer) buffer)
        (user-error "No matching header/source for %s" (buffer-file-name))))))

;;; File-pair scaffolding (C-c n)

(defun eeq/cc--guard-name (base)
  "Include-guard identifier for file base name BASE.
\"my-sensor\" -> \"MY_SENSOR_H\": non-alphanumerics become
underscores, then upcase and suffix _H."
  (concat (upcase (replace-regexp-in-string "[^a-zA-Z0-9]" "_" base)) "_H"))

(defun eeq/cc--write-pair (dir base header-ext source-ext
                           header-body source-body)
  "Create DIR/BASE.HEADER-EXT and DIR/BASE.SOURCE-EXT.
Never overwrite: an existing file is reported and opened as-is.
The header lands in the other window with point in the content
area; the source lands in this window with point after the include
line.  Return the source file's path."
  (let* ((header (expand-file-name (concat base header-ext) dir))
         (source (expand-file-name (concat base source-ext) dir)))
    (make-directory dir t)               ; be total: interactive callers
                                        ; pick existing dirs, lisp callers
                                        ; may not have created them yet
    (dolist (spec `((,header . ,header-body) (,source . ,source-body)))
      (if (file-exists-p (car spec))
          (message "%s exists, opening it as-is" (car spec))
        (with-temp-file (car spec) (insert (cdr spec)))))
    ;; header in the other window, source in this one
    (find-file-other-window header)
    (goto-char (point-min))
    (when (search-forward "#define" nil t)
      (forward-line 2))
    (find-file source)
    (goto-char (point-min))
    (when (search-forward "#include" nil t)
      (forward-line 1))
    source))

(defun eeq/c-new-module (name dir)
  "Create a C module pair in DIR: NAME.h with an include guard and
NAME.c wired to include it.  Existing files are never overwritten;
afterwards the source opens in this window and the header in the
other.  Bound to \\[eeq/c-new-module]."
  (interactive
   (list (read-string "Module name (file base, e.g. sensor): ")
         (read-directory-name "Directory: " default-directory default-directory t)))
  (let* ((guard (eeq/cc--guard-name name))
         (header-body (concat
                       "#ifndef " guard "\n"
                       "#define " guard "\n"
                       "\n"
                       "\n"
                       "\n"
                       "#endif /* " guard " */\n"))
         (source-body (concat "#include \"" name ".h\"\n\n")))
    (message "Created: %s"
             (eeq/cc--write-pair dir name ".h" ".c" header-body source-body))))

(defun eeq/cpp-new-class (name dir)
  "Create a C++ class pair in DIR: NAME.h with an include guard and
the class skeleton (public ctor/dtor, private section), plus
NAME.cpp with empty definitions.  NAME is used verbatim for the
file base and the class.  Existing files are never overwritten;
afterwards the source opens in this window and the header in the
other.  Bound to \\[eeq/cpp-new-class]."
  (interactive
   (list (read-string "Class name (file base, e.g. Motor): ")
         (read-directory-name "Directory: " default-directory default-directory t)))
  (let* ((guard (eeq/cc--guard-name name))
         (header-body (concat
                       "#ifndef " guard "\n"
                       "#define " guard "\n"
                       "\n"
                       "class " name "\n"
                       "{\n"
                       "public:\n"
                       "    " name "();\n"
                       "    ~" name "();\n"
                       "\n"
                       "private:\n"
                       "    \n"
                       "};\n"
                       "\n"
                       "#endif /* " guard " */\n"))
         (source-body (concat
                       "#include \"" name ".h\"\n"
                       "\n"
                       name "::" name "()\n"
                       "{\n"
                       "}\n"
                       "\n"
                       name "::~" name "()\n"
                       "{\n"
                       "}\n")))
    (message "Created: %s"
             (eeq/cc--write-pair dir name ".h" ".cpp" header-body source-body))))

;;; user-defined.el ends here
