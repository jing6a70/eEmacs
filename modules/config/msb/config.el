;;; config.el --- msb: right-click context menus -*- lexical-binding: t; -*-
;; /modules/config/msb/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... msb)),
;;   loaded at startup via (eeq/load-module 'msb).
;;
;; DESCRIPTION
;;   Mouse-menu enhancement, zero external packages:
;;   * context-menu-mode (Emacs 28+): plain right-click (mouse-3)
;;     becomes a context menu assembled from `context-menu-functions';
;;     contents follow the major mode and the buffer text around the
;;     click.  Vanilla mouse-3 region select/delete is REPLACED by
;;     the menu (mouse-1 dragging still selects; S-F10 opens the same
;;     menu from the keyboard).  Verified working.
;;   * msb-mode was tried and REVERTED: it remaps C-mouse-1 to its
;;     own grouped buffer menu, whose nested panes rendered EMPTY in
;;     this environment (pgtk; the menu builds fine in batch, so the
;;     stock mouse-buffer-menu -- which the same popup machinery
;;     renders correctly -- stays).  To retry it someday:
;;       (msb-mode 1)
;;     and if the popup is empty again, blame the pane nesting, not
;;     the buffer list.
;;
;; NOTES
;;   Removal = drop the manifest entry + this directory.

;;; Code:

(when (fboundp 'context-menu-mode)         ; Emacs 28+ guard
  (context-menu-mode 1))

(provide 'config-msb)
;;; config.el ends here
