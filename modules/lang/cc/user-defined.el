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
otherwise fall back to the built-in `ff-get-other-file' (the file's
directory, plus ../include and ../src via `cc-search-directories')."
  (interactive)
  (if-let* ((path (eeq/clangd-switch-source-header)))
      (find-file path)
    (unless (buffer-file-name)
      (user-error "This buffer is not visiting a file"))
    (let ((buffer (current-buffer)))
      (ignore-errors (ff-get-other-file))
      (when (eq (current-buffer) buffer)
        (user-error "No matching header/source for %s" (buffer-file-name))))))

;;; user-defined.el ends here
