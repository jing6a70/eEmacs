;;; config.el --- Hungry Delete: delete all whitespace at once -*- lexical-binding: t; -*-
;; /modules/editor/hungry-delete/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (editor . (hungry-delete ...)),
;;   loaded at startup via (eeq/load-module 'hungry-delete), i.e. (require
;;   'config-hungry-delete <this file>).  This file only assembles options.
;;
;; DESCRIPTION
;;   hungry-delete  Borrows cc-mode's hungry deletion into a global minor
;;                 mode: DEL deletes all preceding whitespace at once
;;                 instead of one character.  With an active region the
;;                 region wins; rectangles fall back to native deletion.
;;
;; KEYS
;;   DEL / C-d    via [remap delete-backward-char] / [remap delete-forward-char]
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package hungry-delete
  :ensure t
  :config
  (global-hungry-delete-mode 1))

(provide 'config-hungry-delete)
;;; config.el ends here
