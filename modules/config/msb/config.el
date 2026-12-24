;;; config.el --- msb: built-in mouse-menu upgrades -*- lexical-binding: t; -*-
;; /modules/config/msb/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... msb)),
;;   loaded at startup via (eeq/load-module 'msb).
;;
;; DESCRIPTION
;;   Level-1 mouse-menu enhancement, zero external packages.  Two
;;   built-in global minor modes:
;;   * context-menu-mode (Emacs 28+): plain right-click (mouse-3)
;;     becomes a context menu assembled from `context-menu-functions';
;;     contents follow the major mode and the buffer text around the
;;     click.  Vanilla mouse-3 region select/delete is REPLACED by
;;     the menu (mouse-1 dragging still selects; S-F10 opens the same
;;     menu from the keyboard).
;;   * msb-mode ("mouse select buffer"): the C-mouse-1 buffer menu
;;     becomes grouped and customizable instead of a flat name list.
;;   Neither touches the C-c l keymap family, nor the eglot/corfu
;;   mouse handling (mode-line menus, corfu child-frame ignore map).
;;
;; NOTES
;;   Experiment branch main-msb.  Verdict pending real use; removal
;;   = drop the manifest entry + this directory.

;;; Code:

(when (fboundp 'context-menu-mode)         ; Emacs 28+ guard
  (context-menu-mode 1))

(msb-mode 1)

(provide 'config-msb)
;;; config.el ends here
