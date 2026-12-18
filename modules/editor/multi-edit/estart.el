;;; estart.el --- multi-edit module entry point -*- lexical-binding: t; -*-
;; /modules/editor/multi-edit/estart.el
;; Loads user-defined.el then user-keybind.el.

;;; Code:

(load (expand-file-name "user-defined.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "user-keybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
