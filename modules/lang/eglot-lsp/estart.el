;;; estart.el --- eglot-lsp module entry point -*- lexical-binding: t; -*-
;; /modules/lang/eglot-lsp/estart.el
;; Loads eglot-lsp-start.el then ekeybind.el.

;;; Code:

(load (expand-file-name "eglot-lsp-start.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
