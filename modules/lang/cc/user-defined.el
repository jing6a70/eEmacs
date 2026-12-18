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

;;; treemacs right-click: the CProject submenu

(declare-function treemacs-project-at-point "treemacs-workspaces" ())
(declare-function treemacs-project->path "treemacs-structs" (project))
(declare-function treemacs-node-at-point "treemacs-core-utils" ())
(declare-function treemacs-button-get "treemacs-core-utils" (button prop))
(declare-function treemacs--parent-dir "treemacs-core-utils" (path))

(defun eeq/cc--c-project-p (root)
  "Non-nil when the directory ROOT looks like C/C++.
CMakeLists.txt alone counts (the usual case in this setup);
otherwise any C-family source/header directly in it does."
  (or (file-exists-p (expand-file-name "CMakeLists.txt" root))
      (directory-files root nil "\\.\\(c\\|cc\\|cpp\\|h\\|hpp\\)\\'")))

(defun eeq/cc--treemacs-project-root ()
  "Path of the project under point in the treemacs buffer, or nil.
Called from the right-click menu builder, where point already sits
on the clicked node."
  (when-let* ((project (treemacs-project-at-point)))
    (treemacs-project->path project)))

(defun eeq/cc--treemacs-click-dir ()
  "The directory targeted by the treemacs right-click.
The clicked node itself when it is a directory (subfolder or
project root); the clicked FILE's parent directory otherwise.
nil when point is not on a node."
  (when-let* ((node (treemacs-node-at-point)))
    (let ((path (treemacs-button-get node :path)))
      (if (file-directory-p path)
          path
        (treemacs--parent-dir path)))))

(defun eeq/cc--treemacs-cproject-menu ()
  "Build the CProject submenu items, at right-click time.
Offered when the clicked project is C/C++, when the clicked folder
itself is, or when the clicked folder is still empty (creating a
module there is how you bootstrap one).  Otherwise an inert note
-- the same fallback shape treemacs itself uses for its empty
project.el submenu."
  (if-let* ((dir (eeq/cc--treemacs-click-dir))
            (_ (or (when-let* ((root (eeq/cc--treemacs-project-root)))
                     (eeq/cc--c-project-p root))
                   (eeq/cc--c-project-p dir)
                   (directory-empty-p dir))))
      (list (vector "New C Module" #'eeq/cc-treemacs-new-module)
            (vector "New C++ Class" #'eeq/cc-treemacs-new-class))
    (list (vector "Not a C/C++ location" #'ignore))))

(defun eeq/cc--new-pair (dir name cpp?)
  "Create DIR/NAME.h and DIR/NAME.c (or .cpp when CPP?), silently.
The pair lands on disk with full skeletons but is NEVER displayed:
each fresh file is visited off-screen (find-file-noselect), filled
by auto-insert (guard / wired include), the class skeleton and the
ctor/dtor definitions expand on top in the C++ case, then the
buffer is saved and killed.  Opening is left to the user; treemacs'
file watch lists the pair immediately.  Existing files are never
touched."
  (let* ((header (expand-file-name (concat name ".h") dir))
         (source (expand-file-name
                  (concat name (if cpp? ".cpp" ".c")) dir)))
    (dolist (file (list header source))
      (unless (file-exists-p file)
        (make-directory (file-name-directory file) t)
        (write-region "" nil file nil 0)
        (with-current-buffer (find-file-noselect file)
          ;; auto-insert filled guard / incw on the off-screen visit
          (cond ((and cpp? (equal file header))
                 (goto-char (point-min))
                 (when (search-forward "#define" nil t)
                   (forward-line 2))
                 (eeq/cc-insert-snippet "class"))
                ((and cpp? (equal file source))
                 (goto-char (point-max))
                 (eeq/cc-insert-snippet "cppdefs")))
          (save-buffer)
          (kill-buffer))))
    source))

(defun eeq/cc-treemacs-new-module ()
  "From the treemacs right-click menu: create a C module pair.
Prompts for the base name (suggestion: Module); the pair lands in
the right-clicked folder (a file node means its parent), silently
-- guard and wired include included, opening left to the user."
  (interactive)
  (if-let* ((dir (eeq/cc--treemacs-click-dir)))
      (let ((name (read-string "Module name (file base): " "Module")))
        (message "Created: %s" (eeq/cc--new-pair dir name nil)))
    (user-error "Right-click on a folder or project node")))

(defun eeq/cc-treemacs-new-class ()
  "From the treemacs right-click menu: create a C++ class pair.
Prompts for the class name (suggestion: Object); NAME.h and NAME.cpp
land in the right-clicked folder, silently -- guard, class
skeleton, wired include and ctor/dtor definitions included."
  (interactive)
  (if-let* ((dir (eeq/cc--treemacs-click-dir)))
      (let ((name (read-string "Class name (file base): " "Object-Class")))
        (message "Created: %s" (eeq/cc--new-pair dir name t)))
    (user-error "Right-click on a folder or project node")))

;;; user-defined.el ends here
