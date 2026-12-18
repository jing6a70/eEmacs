;;; config.el --- treemacs: file tree project explorer -*- lexical-binding: t; -*-
;; /modules/display/treemacs/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (display . (treemacs ...)).
;;   use-package and options here; custom functions in treemacs-project.el,
;;   hooks at that file's bottom, key bindings in ekeybind.el, all loaded
;;   via estart.el.

;;; Code:

(use-package treemacs
  :ensure t
  :defer t
  :init
  (setq treemacs-persist-file nil)
  :config
  (setq treemacs-width 32)
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-git-mode 'deferred))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-treemacs)
;;; config.el ends here
