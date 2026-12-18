;;; user-defined.el --- lsp custom functions -*- lexical-binding: t; -*-
;; /modules/lang/lsp/user-defined.el
;; Loaded by estart.el.

;;; Code:

(defun eeq/eglot-ensure-with-server (server install-hint)
  "Start Eglot when SERVER is in PATH; otherwise warn with INSTALL-HINT.
Keeps one missing language server from breaking the others."
  (if (executable-find server)
      (eglot-ensure)
    (display-warning
     'eglot
     (format "%s not found in PATH; LSP disabled for this buffer.\n  %s"
             server install-hint))))

;;; user-defined.el ends here
