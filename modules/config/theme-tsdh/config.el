;;; config.el --- Theme: tsdh-dark -*- lexical-binding: t; -*-
;; /modules/config/theme-tsdh/config.el
;;
;; SYNOPSIS
;;   Alternative theme module: register this in eeq/module-manifest
;;   instead of theme-dracula to switch.  Only one theme module at a
;;   time.
;;
;; DESCRIPTION
;;   tsdh-dark, built into every Emacs.  The minimal choice: no
;;   package dependency at all -- useful on a fresh machine before
;;   MELPA is reachable.  No fallback chain by design.

;;; Code:

(load-theme 'tsdh-dark t)

(provide 'config-theme-tsdh)
;;; config.el ends here
