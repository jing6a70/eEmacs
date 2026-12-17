;;; config.el --- Theme: doom-dracula -*- lexical-binding: t; -*-
;; /modules/config/theme-dracula/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... theme-dracula)).
;;   Exactly one theme module is registered at a time; switching themes
;;   means swapping this entry for theme-doom-one / theme-modus /
;;   theme-tsdh.
;;
;; DESCRIPTION
;;   doom-dracula, from the doom-themes package (MELPA).  No fallback
;;   chain by design: if doom-themes is missing, the module load fails
;;   with a startup warning and no theme is applied.
;;
;; NOTES
;;   Theme selection lives in the manifest only.  Do not use
;;   M-x customize-themes: it records custom-enabled-themes in
;;   .config-auto.el, which then fights with this module over the
;;   active theme.

;;; Code:

(load-theme 'doom-dracula t)

(provide 'config-theme-dracula)
;;; config.el ends here
