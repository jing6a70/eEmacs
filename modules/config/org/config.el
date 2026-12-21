;;; config.el --- org: factory defaults for reading -*- lexical-binding: t; -*-
;; /modules/config/org/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... org ...)).
;;   Built-in Org tuning only -- no packages here.  Both setqs run at
;;   startup, before org.el ever loads; defcustom never clobbers an
;;   already-set value, so the order is safe.
;;
;; DESCRIPTION
;;   org-hide-emphasis-markers   Read **bold** / =verbatim= without
;;                               the markers on screen; they reappear
;;                               at point while editing.  The factory
;;                               default (nil, verified on Org 9.8.7)
;;                               leaves the raw stars visible in every
;;                               README and doc table.
;;   org-startup-folded          Open org files folded to the
;;                               outline, TAB enters a section.  Since
;;                               Org 9.8 the factory default is
;;                               showeverything: a 300-line doc opens
;;                               fully expanded.  Heading navigation
;;                               pairs with M-g i (consult-imenu).
;;
;; NOTES
;;   This is display-tuning for the docs-as-org workflow (the ~70
;;   org files in this repository); agenda/capture/GTD are
;;   deliberately NOT configured here -- that would be a direction
;;   decision, not a default fix.

;;; Code:

(defvar org-hide-emphasis-markers)          ; org.el defcustom
(defvar org-startup-folded)                 ; org.el defcustom

(setq org-hide-emphasis-markers t)
(setq org-startup-folded 'overview)

(provide 'config-org)
;;; config.el ends here
