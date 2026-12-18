;;; user-defined.el --- lsp custom functions -*- lexical-binding: t; -*-
;; /modules/lang/eglot-lsp/user-defined.el
;; Loaded by estart.el.
;;
;; The single shared entry point of the LSP base layer: every language
;; module (cc, and future go / rust / ...) calls it from its
;; eeq/<server>-start hook body.

;;; Code:

(defvar eeq/eglot--warned-servers (make-hash-table :test #'equal)
  "Servers already reported missing this Emacs session.
Opening twenty files in a project whose server is not installed must
warn once, not twenty times.")

(defun eeq/eglot-ensure-with-server (server install-hint)
  "Start Eglot for the current buffer when SERVER is in PATH.
Otherwise warn once per session with INSTALL-HINT: a missing server
for one language never blocks the others."
  (if (executable-find server)
      (eglot-ensure)
    (unless (gethash server eeq/eglot--warned-servers)
      (puthash server t eeq/eglot--warned-servers)
      (display-warning
       'eglot
       (format "%s not found in PATH; LSP off for this language.\n  %s"
               server install-hint)))))

;;; user-defined.el ends here
