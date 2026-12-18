;;; view-init.el --- view: open init file helper -*- lexical-binding: t; -*-
;; /modules/config/view/view-init.el
;; Loaded by estart.el.

;;; Code:

(defun view-open-init-file ()
  "Open the init file."
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))

;;; view-init.el ends here
