;;; config.el --- Undo Tree: branching undo history -*- lexical-binding: t; -*-
;; /modules/editor/undo-tree/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (editor . (undo-tree ...)), loaded
;;   at startup via (eeq/load-module 'undo-tree), i.e. (require
;;   'config-undo-tree <this file>).  This file only assembles options.
;;
;; DESCRIPTION
;;   undo-tree  Replaces the linear undo history with a tree: after undoing,
;;              a new edit grows a fresh branch instead of silently discarding
;;              the undone one.  Nothing is ever lost by redoing.
;;
;; KEYS
;;   C-/      undo-tree-undo
;;   M-_      undo-tree-redo
;;   C-x u    undo-tree-visualize   branch picker in a dedicated buffer
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package undo-tree
  :ensure t
  :init (global-undo-tree-mode 1)
  :custom
  (undo-tree-auto-save-history nil))

(provide 'config-undo-tree)
;;; config.el ends here
