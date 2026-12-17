;;; config.el --- Theme: modus-vivendi-tinted -*- lexical-binding: t; -*-
;; /modules/config/theme-modus/config.el
;;
;; SYNOPSIS
;;   Alternative theme module: register this in eeq/module-manifest
;;   instead of theme-dracula to switch.  Only one theme module at a
;;   time.
;;
;; DESCRIPTION
;;   modus-vivendi-tinted, built into Emacs 29+.  The light sibling is
;;   modus-operandi-tinted; the whole modus family is adjustable with
;;   M-x modus-themes-customize.  No fallback chain by design.

;;; Code:

(load-theme 'modus-vivendi-tinted t)

(provide 'config-theme-modus)
;;; config.el ends here
