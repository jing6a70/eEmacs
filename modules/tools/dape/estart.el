;;; estart.el --- dape module entry point -*- lexical-binding: t; -*-
;; /modules/tools/dape/estart.el
;; Loads dape-remote.el then ekeybind.el.

;;; Code:

(load (expand-file-name "dape-remote.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
