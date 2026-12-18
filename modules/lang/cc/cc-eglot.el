;;; cc-eglot.el --- C/C++: clangd via Eglot -*- lexical-binding: t; -*-
;; /modules/lang/cc/cc-eglot.el
;;
;; Loaded by estart.el after cc/config.el has loaded the eglot-lsp module.
;; Covers two jobs: start clangd through the shared LSP entry, and switch
;; between a header and its source file.  Mode hooks live at the bottom.

;;; Code:

;;; Declarations

;; Declarations come before the definitions that use them.
(declare-function eeq/eglot-lsp-ensure-with-server "config-eglot-lsp"
                  (server install-hint))
(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot--TextDocumentIdentifier "eglot")
(declare-function eglot-uri-to-path "eglot" (uri))
(declare-function jsonrpc-request "jsonrpc" (server method params &rest args))

;;; Public

;;;; Starting clangd

(defun eeq/cc-clangd-start ()
  "Start Eglot with clangd for the current C-family buffer if it is installed."
  (eeq/eglot-lsp-ensure-with-server "clangd" "Install: sudo apt install clangd"))

;;;; Header <-> source switcher

(defun eeq/cc-clangd-switch-source-header ()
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

(defun eeq/cc-eglot-switch-header ()
  "Switch between the C/C++ header and its source file.
Prefer clangd's own switchSourceHeader (it knows the build layout);
otherwise fall back to the built-in `ff-get-other-file', which -- with
ff-always-try-to-create on (config.el) -- CREATES the missing
counterpart and lets auto-insert fill in its skeleton; the error
message only fires when even that has nowhere to go."
  (interactive)
  (if-let* ((path (eeq/cc-clangd-switch-source-header)))
      (find-file path)
    (unless (buffer-file-name)
      (user-error "This buffer is not visiting a file"))
    (let ((buffer (current-buffer)))
      (ignore-errors (ff-get-other-file))
      (when (eq (current-buffer) buffer)
        (user-error "No matching header/source for %s" (buffer-file-name))))))

;;; Hooks

;; The tree-sitter variants mirror eglot-server-programs' registration and
;; only exist when Emacs was built with tree-sitter (hence the fboundp).
(add-hook 'c-mode-hook #'eeq/cc-clangd-start)
(add-hook 'c++-mode-hook #'eeq/cc-clangd-start)
(add-hook 'objc-mode-hook #'eeq/cc-clangd-start)
(when (fboundp 'c-ts-mode)
  (add-hook 'c-ts-mode-hook #'eeq/cc-clangd-start)
  (add-hook 'c++-ts-mode-hook #'eeq/cc-clangd-start))

;;; cc-eglot.el ends here
