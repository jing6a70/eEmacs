;;; estart.el --- multi-edit module entry point -*- lexical-binding: t; -*-
;; /modules/editor/multi-edit/estart.el
;; Loads multi-edit-occur.el then ekeybind.el.

;;; Code:

(load (expand-file-name "multi-edit-occur.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
