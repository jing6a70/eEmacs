;;; config.el --- Frame, windows and display behavior -*- lexical-binding: t; -*-
;; /modules/config/view/config.el
;;
;; SYNOPSIS
;;   Second entry of the config category in eeq/module-manifest.
;;
;; DESCRIPTION
;;   Pure display behavior: no splash screen, no bell, bar cursor,
;;   near-edge scrolling, line numbers, column and current-function in
;;   the mode line, window undo (winner) and Shift-arrow switching,
;;   dialog boxes off, and auto-reverting of externally changed files.
;;   The minibuffer completion UI is NOT configured here -- that is
;;   modules/completion/vertico/config.el (fido stays off; the two
;;   fight over the same minibuffer).
;;
;; NOTES
;;   menu-bar / tool-bar / scroll-bar and the font are handled even
;;   earlier, in early-init.el, before the first frame exists.

;;; Code:

(setq inhibit-splash-screen t)
(setq initial-scratch-message nil)

(setq ring-bell-function 'ignore)

(setq-default cursor-type 'bar)
(setq cursor-in-non-selected-windows nil)
(blink-cursor-mode -1)

(setq scroll-conservatively 101)
(setq scroll-margin 2)

(column-number-mode 1)
(which-function-mode 1)

(winner-mode 1)
(windmove-default-keybindings)

(setq use-dialog-box nil)

(global-auto-revert-mode 1)
(setq auto-revert-avoid-polling t)
(setq auto-revert-verbose t)

(when (version<= "26.1" emacs-version)
  (global-display-line-numbers-mode t))

(when (version<= "28.1" emacs-version)
  (setq read-extended-command-predicate
        #'command-completion-default-include-p))

(when (version<= "29.1" emacs-version)
  (pixel-scroll-precision-mode 1))

;; F2 打开 init.el(个人便利键; 各模块的键位就近写在各自 config.el 里)
(defun eeq/open-init-file ()
  "Open the init file."
  (interactive)
  (find-file (expand-file-name "init.el" user-emacs-directory)))

(global-set-key (kbd "<f2>") #'eeq/open-init-file)

(provide 'config-view)
;;; config.el ends here
