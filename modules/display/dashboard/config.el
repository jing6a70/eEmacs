;;; config.el --- Dashboard: Emacs startup screen -*- lexical-binding: t; -*-
;; /modules/display/dashboard/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (ui . (dashboard ...)), loaded at
;;   startup via (eeq/load-module 'dashboard), i.e. (require
;;   'config-dashboard <this file>).  This file only assembles options.
;;
;; DESCRIPTION
;;   dashboard  An extensible startup screen with sections for projects,
;;              recent files and bookmarks.  The project list is project.el's
;;              own history (project-list-file), shared with C-x p p and the
;;              treemacs module -- one source of truth.
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package dashboard
  :ensure t
  :init
  (setq dashboard-items '((projects . 10)
                          (recents . 5)
                          (bookmarks . 3))
        dashboard-projects-backend 'project-el
        dashboard-startup-banner 'logo
        dashboard-center-content t)
  :config
  (dashboard-setup-startup-hook))

(provide 'config-dashboard)
;;; config.el ends here
