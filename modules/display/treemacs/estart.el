;;; estart.el --- treemacs module entry point -*- lexical-binding: t; -*-
;; /modules/display/treemacs/estart.el
;; Loads user-defined.el then user-keybind.el.

;;; Code:

(load (expand-file-name "user-defined.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "user-keybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
