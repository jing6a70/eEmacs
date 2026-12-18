;;; config.el --- Editing behavior and C style -*- lexical-binding: t; -*-
;; /modules/config/edit/config.el
;;
;; SYNOPSIS
;;   Third entry of the config category in eeq/module-manifest.
;;
;; DESCRIPTION
;;   File hygiene (no backups, final newline, UTF-8, trash-can deletes),
;;   editing conveniences (paired parens, overwrite-on-type, dired
;;   two-pane moves, repeat-mode) and persistence (recentf, savehist,
;;   save-place).  C-family code uses the Stroustrup style with
;;   4-column space indentation and one-level case labels
;;   (case-label '+), matching C projects' .clang-format
;;   (IndentCaseLabels: true) so clangd and cc-mode never fight.
;;
;; NOTES
;;   Undo capacity is governed by undo-tree, not here:
;;   undo-tree-mode raises the buffer-local undo limits to
;;   undo-tree-limit (default 80M), so any undo-limit set in this file
;;   stops mattering -- see modules/editor/undo-tree/README.zh.org.
;;
;;   Disabled-command unlocks (put ... 'disabled nil) collect here.

;;; Code:

(setq make-backup-files nil)

(setq dired-dwim-target t)

(show-paren-mode t)

(delete-selection-mode 1)

(prefer-coding-system 'utf-8)

(setq require-final-newline t)

(recentf-mode 1)

(savehist-mode 1)

(setq delete-by-moving-to-trash t)

(electric-pair-mode t)

(save-place-mode 1)

(when (version<= "28.1" emacs-version)
  (repeat-mode 1))

(setq c-default-style "stroustrup")
(setq-default indent-tabs-mode nil)

(setq-default tab-width 4)
(setq c-basic-offset 4)

;; switch 的 case/default 标签相对 switch 缩进一级(Emacs 31 内置 cc-mode 的
;; case-label 默认是 0, 即 case 与 switch 平齐的内核/LLVM 风格).  这里改成 +
;; 以三方对齐: 本行 = 工程 .clang-format 的 IndentCaseLabels: true =
;; snippets/c-mode/switch 的写法, clangd 实时格式化与 cc-mode 电缩进不再打架.
;; 想改回平齐: 删除本 hook, 并把工程 .clang-format 的 IndentCaseLabels 改回 false.
(add-hook 'c-mode-common-hook
          (lambda () (c-set-offset 'case-label '+)))

(put 'downcase-region 'disabled nil)

(provide 'config-edit)
;;; config.el ends here
