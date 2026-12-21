;;; config.el --- ace-window: one-key jump to any window -*- lexical-binding: t; -*-
;; /modules/display/ace-window/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (display . (... ace-window)), loaded
;;   at startup via (eeq/load-module 'ace-window), i.e. (require 'config-ace-window
;;   <this file>).  Pure use-package module: no custom code, no estart.el.
;;   Every factory default kept here is interpreted in the module READMEs.
;;
;; DESCRIPTION
;;   ace-window  One-key direct jump to any window: while the labels show,
;;               every window's top-left corner gets a red char (digits by
;;               default; windows numbered top-down, left-to-right, so the
;;               top-left window is always 1); type the char, point moves
;;               there.  With one or two windows it degrades to plain
;;               other-window (aw-dispatch-when-more-than).  A mid-call
;;               dispatch (press ? while labels show) deletes, swaps,
;;               moves, copies or splits windows -- no one-off packages
;;               needed for those.  Depends on avy, pulled in by package.el.
;;               Complements the built-ins wired in modules/config/view/
;;               config.el: windmove (directional) and winner-mode
;;               (layout undo).
;;
;; KEYS
;;   M-o    ace-window     jump; C-u = swap current/target, C-u C-u = delete
;;   C-x o  other-window    unchanged; repeat-mode (edit module) lets o repeat
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package ace-window
  :ensure t
  :bind ("M-o" . ace-window))

(provide 'config-ace-window)
;;; config.el ends here
