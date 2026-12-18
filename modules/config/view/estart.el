;;; estart.el --- view module entry point -*- lexical-binding: t; -*-
;; /modules/config/view/estart.el
;; Loads view-init.el then ekeybind.el.

;;; Code:

(load (expand-file-name "view-init.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
