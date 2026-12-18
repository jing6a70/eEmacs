;;; config.el --- view: frame, windows and display behavior -*- lexical-binding: t; -*-
;; /modules/config/view/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... view ...)).
;;   Display options here; custom functions in view-init.el, key bindings in
;;   ekeybind.el, both loaded via estart.el.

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

;; Accept y/n instead of typing the full "yes"/"no" at yes-or-no prompts.
(setq use-short-answers t)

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

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-view)
;;; config.el ends here
