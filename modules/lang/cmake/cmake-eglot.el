;;; cmake-eglot.el --- cmake: eglot reconnect after a configure -*- lexical-binding: t; -*-
;; /modules/lang/cmake/cmake-eglot.el
;; Loaded by estart.el.  eglot is optional at runtime (fboundp-guarded).

;;; Code:

;;; Declarations

(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot-reconnect "eglot" (server &optional interactive))

;;; Internal

(defun eeq/cmake--reconnect-eglot (root)
  "Reconnect eglot sessions in buffers under ROOT.
No-op when eglot is not loaded (fboundp-guarded, so this module never
requires eglot-lsp / cc).  clangd reads the compilation DB once at startup,
so a fresh DB only takes effect after a reconnect."
  (when (fboundp 'eglot-managed-p)
    (dolist (buf (buffer-list))
      (with-current-buffer buf
        (when (and buffer-file-name
                   (file-in-directory-p buffer-file-name root)
                   (eglot-managed-p))
          (ignore-errors
            (when-let* ((server (eglot-current-server)))
              (eglot-reconnect server))))))))

;;; cmake-eglot.el ends here
