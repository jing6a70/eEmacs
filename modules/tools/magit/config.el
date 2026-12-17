;;; config.el --- A Git Porcelain inside Emacs -*- lexical-binding: t; -*-
;; /modules/tools/magit/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (tools . (magit ...)), loaded
;;   at startup via (eeq/load-module 'magit), i.e. (require 'config-magit
;;   <this file>).  This file only assembles: options, bindings, hooks
;;   -- no commands are defined here.  Every option is interpreted at
;;   length in README.org.
;;
;; DESCRIPTION
;;   magit    Status, staging, committing, branching, rebasing and
;;            transferring, driven by transient two-stage keys; the
;;            bottom of the screen always lists the next level.
;;   diff-hl  Draws added/deleted/changed lines in the fringe (graphical
;;            frames) or the margin (terminals), hooked into magit's
;;            refresh cycle so the indicators follow every git op.
;;
;; SEE ALSO
;;   README.org -- English usage notes; README.zh.org -- the Chinese
;;   edition.  Both carry per-option commentary (value, factory
;;   default, rationale, revert) and the daily workflows.

;;; Code:

(use-package magit
  :ensure t
  :bind (("C-x g"   . magit-status)
         ("C-x M-g" . magit-dispatch))
  :config
  (setq magit-display-buffer-function
        #'magit-display-buffer-fullframe-status-v1)
  (setq magit-bury-buffer-function
        #'magit-restore-window-configuration-and-bury-buffer)
  (setq magit-diff-refine-hunk 'all)
  (setq magit-save-repository-buffers 'dontask)
  (setq magit-revision-show-gravatars t)
  (setq git-commit-summary-max-length 50)
  (setq git-commit-fill-column 72)
  (setq magit-refresh-status-buffer nil))

(use-package diff-hl
  :ensure t
  :hook ((magit-pre-refresh  . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  (global-diff-hl-mode)
  (diff-hl-flydiff-mode t)
  (setq diff-hl-show-staged-changes t)
  (unless (display-graphic-p)
    (setq diff-hl-side 'right)
    (diff-hl-margin-mode)))

(provide 'config-magit)
;;; config.el ends here
