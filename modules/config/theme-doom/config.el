;;; config.el --- Theme: doom -*- lexical-binding: t; -*-
;; /modules/config/theme-doom/config.el
;;
;; SYNOPSIS
;;   Alternative theme module: register this in eeq/module-manifest
;;   instead of theme-dracula to switch.  Only one theme module at a
;;   time.
;;
;; DESCRIPTION
;;   doom-one (the dark variant; doom-themes also ships doom-one-light
;;   -- copy this file as theme-doom-one-light to use it), from the
;;   doom-themes package (MELPA).  No fallback chain by design.

;;; Code:

(use-package doom-themes
  :ensure t
  :demand t
  :config
  (load-theme 'doom-dracula t)
  (doom-themes-org-config))

(provide 'config-theme-doom)
;;; config.el ends here
