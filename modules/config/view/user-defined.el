;;; user-defined.el --- view custom functions -*- lexical-binding: t; -*-
;; /modules/config/view/user-defined.el
;; Loaded by estart.el.

;;; Code:

(defun eeq/open-init-file ()
  "Open the init file."
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))

;;; user-defined.el ends here
