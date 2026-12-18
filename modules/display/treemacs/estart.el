;;; estart.el --- treemacs module entry point -*- lexical-binding: t; -*-
;; /modules/display/treemacs/estart.el
;; Loads treemacs-project.el then ekeybind.el.

;;; Code:

(load (expand-file-name "treemacs-project.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
