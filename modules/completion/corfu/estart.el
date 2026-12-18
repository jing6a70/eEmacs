;;; estart.el --- corfu module entry point -*- lexical-binding: t; -*-
;; /modules/completion/corfu/estart.el
;; Loads corfu-backends.el, corfu-eglot.el, then ekeybind.el.

;;; Code:

(load (expand-file-name "corfu-backends.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "corfu-eglot.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
