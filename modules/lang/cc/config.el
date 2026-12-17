;;; config.el --- C/C++: clangd via Eglot -*- lexical-binding: t; -*-
;; /modules/lang/cc/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (cc ...)), loaded at
;;   startup via (eeq/load-module 'cc), i.e. (require 'config-cc <this
;;   file>).  Depends on the lsp module (loaded first through the manifest);
;;   this file wires clangd for the C family and owns the header/source
;;   switcher.
;;
;; DESCRIPTION
;;   clangd  The LSP server for c-mode / c++-mode / objc-mode (also the
;;          tree-sitter variants).  Started through eeq/eglot-ensure-with-server,
;;          so a missing clangd only warns.  Registered explicitly with
;;          --background-index: one file open is enough to index the whole
;;          project through compile_commands.json; ccls stays as fallback.
;;
;; KEYS
;;   F4         eeq/eglot-switch-header   header <-> source
;;   C-c l .    eeq/eglot-switch-header   the same, from the lsp prefix
;;   C-c .      xref-find-definitions    shadows cc-mode's c-set-style
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(eeq/load-module 'lsp)

(defun eeq/clangd-start ()
  "Start Eglot with clangd for the current C/C++ buffer if it is installed."
  (eeq/eglot-ensure-with-server "clangd" "安装: sudo apt install clangd"))

(add-hook 'c-mode-hook #'eeq/clangd-start)
(add-hook 'c++-mode-hook #'eeq/clangd-start)
(add-hook 'objc-mode-hook #'eeq/clangd-start)

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               (cons '(c-mode c-ts-mode c++-mode c++-ts-mode objc-mode)
                     (eglot-alternatives '(("clangd" "--background-index")
                                           "ccls")))))

(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot--TextDocumentIdentifier "eglot")
(declare-function eglot-uri-to-path "eglot" (uri))
(declare-function jsonrpc-request "jsonrpc" (server method params &rest args))

(defconst eeq/cc-source-extensions '("c" "cc" "cpp" "cxx" "m" "mm"))
(defconst eeq/cc-header-extensions '("h" "hh" "hpp" "hxx" "inl" "inc"))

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

(with-eval-after-load 'cc-mode
  (dolist (map '(c-mode-map c++-mode-map objc-mode-map))
    (keymap-set (symbol-value map) "<f4>" #'eeq/eglot-switch-header)
    (keymap-set (symbol-value map) "C-c ." #'xref-find-definitions)))

(keymap-set eeq/eglot-view-keymap "." #'eeq/eglot-switch-header)

(provide 'config-cc)
;;; config.el ends here
