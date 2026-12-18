;;; user-defined.el --- cc custom functions -*- lexical-binding: t; -*-
;; /modules/lang/cc/user-defined.el
;; Loaded by estart.el.

;;; Code:

(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot--TextDocumentIdentifier "eglot")
(declare-function eglot-uri-to-path "eglot" (uri))
(declare-function jsonrpc-request "jsonrpc" (server method params &rest args))

(defconst eeq/cc-source-extensions '("c" "cc" "cpp" "cxx" "m" "mm"))
(defconst eeq/cc-header-extensions '("h" "hh" "hpp" "hxx" "inl" "inc"))

(defun eeq/clangd-start ()
  "Start Eglot with clangd for the current C/C++ buffer if it is installed."
  (eeq/eglot-ensure-with-server "clangd" "Install: sudo apt install clangd"))

(defun eeq/cc--counterpart-extensions (ext)
  "Return the source/header extensions matching EXT (or nil)."
  (cond ((member ext eeq/cc-source-extensions) eeq/cc-header-extensions)
        ((member ext eeq/cc-header-extensions) eeq/cc-source-extensions)))

(defun eeq/cc--find-counterpart ()
  "Find the same-named header/source of the current buffer, or nil.
Searches the current directory first, then the whole project."
  (let* ((file (buffer-file-name))
         (ext (and file (downcase (or (file-name-extension file) ""))))
         (stem (and file (file-name-sans-extension
                          (file-name-nondirectory file))))
         (exts (and file (eeq/cc--counterpart-extensions ext)))
         (dir (and file (file-name-directory file)))
         found)
    (when (and file exts)
      (dolist (e exts)
        (when (null found)
          (let ((f (expand-file-name (concat stem "." e) dir)))
            (when (file-exists-p f) (setq found f)))))
      (when (null found)
        (let* ((project (ignore-errors (project-current)))
               (files (and project (ignore-errors (project-files project)))))
          (dolist (f files)
            (when (null found)
              (when (and (string= stem (file-name-sans-extension
                                        (file-name-nondirectory f)))
                         (member (downcase (or (file-name-extension f) ""))
                                 exts))
                (setq found f))))))
      found)))

(defun eeq/eglot-switch-header ()
  "Switch between the C/C++ header and its source file.
Uses clangd's switchSourceHeader when Eglot manages the buffer; otherwise
looks for a same-named file with the counterpart extension in the current
directory or anywhere in the project."
  (interactive)
  (let ((path (when (eglot-managed-p)
                (ignore-errors
                  (jsonrpc-request (eglot-current-server)
                                   :textDocument/switchSourceHeader
                                   (eglot--TextDocumentIdentifier))))))
    (when (and (stringp path) (string-prefix-p "file://" path))
      (setq path (eglot-uri-to-path path)))
    (if (and (stringp path) (not (string-empty-p path)))
        (find-file path)
      (let ((other (eeq/cc--find-counterpart)))
        (if other
            (find-file other)
          (user-error "No matching header/source for %s"
                      (or (buffer-file-name) (buffer-name))))))))

;;; user-defined.el ends here
