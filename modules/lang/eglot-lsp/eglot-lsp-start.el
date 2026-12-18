;;; eglot-lsp-start.el --- shared LSP start entry -*- lexical-binding: t; -*-
;; /modules/lang/eglot-lsp/eglot-lsp-start.el
;; Loaded by estart.el.
;;
;; The single shared entry point of the LSP base layer: every language
;; module (cc, and future go / rust / ...) calls it from its
;; <module>-<server>-start hook body.

;;; Code:

;;; Declarations

(declare-function eglot-ensure "eglot")

;;; Variables

(defvar eglot-lsp--warned-servers (make-hash-table :test #'equal)
  "Servers already reported missing this Emacs session.
Opening twenty files in a project whose server is not installed must
warn once, not twenty times.")

;;; Public

(defun eeq/eglot-lsp-ensure-with-server (server install-hint)
  "Start Eglot for the current buffer when SERVER is in PATH.
Otherwise warn once per session with INSTALL-HINT: a missing server
for one language never blocks the others."
  (if (executable-find server)
      (eglot-ensure)
    (unless (gethash server eglot-lsp--warned-servers)
      (puthash server t eglot-lsp--warned-servers)
      (display-warning
       'eglot
       (format "%s not found in PATH; LSP off for this language.\n  %s"
               server install-hint)))))

;;; eglot-lsp-start.el ends here
