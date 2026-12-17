;;; config.el --- Eat: Emulate A Terminal -*- lexical-binding: t; -*-
;; /modules/tools/eat/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (tools . (eat ...)), loaded at
;;   startup via (eeq/load-module 'eat), i.e. (require 'config-eat <this
;;   file>).  This file only assembles: deferred commands and one binding.
;;
;; DESCRIPTION
;;   eat  A terminal emulator written entirely in Emacs Lisp, fast enough to
;;        run full-screen TUI programs (opencode, etc.).  shell/eshell are
;;        line-mode shells, not terminals; for TUI programs use Eat.
;;        TERM is picked from display capabilities (eat-truecolor /
;;        eat-256color ...) -- never set it to dumb.
;;
;; KEYS
;;   C-x p t    eat-project   terminal in the project root (project.el map)
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package eat
  :ensure t
  :commands (eat eat-project eat-project-other-window))

(with-eval-after-load 'project
  (keymap-set project-prefix-map "t" #'eat-project))

(provide 'config-eat)
;;; config.el ends here
