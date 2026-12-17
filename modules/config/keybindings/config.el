;;; config.el --- Personal global keybindings -*- lexical-binding: t; -*-
;; /modules/config/keybindings/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... keybindings)),
;;   the last entry of the config category.  The one home for personal
;;   global keys; module-specific keys live next to their modules.
;;
;; DESCRIPTION
;;   F2       eeq/open-init-file    open the config entry point
;;   C-x C-b  ibuffer              replaces the default buffer-menu
;;
;; NOTES
;;   config runs before the feature categories, which is fine while no
;;   module binds the same keys (modules own C-c prefixes; these two are
;;   F2 and C-x C-b).  If a conflict ever appears, give keybindings its
;;   own trailing manifest category so personal keys regain the last
;;   word.

;;; Code:

(defun eeq/open-init-file ()
  "Open the init file."
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))

(global-set-key (kbd "<f2>") #'eeq/open-init-file)

(global-set-key (kbd "C-x C-b") #'ibuffer)

(provide 'config-keybindings)
;;; config.el ends here
