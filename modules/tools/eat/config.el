;;; config.el --- eat: pure-Elisp terminal -*- lexical-binding: t; -*-
;; /modules/tools/eat/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (tools . (eat ...)), loaded
;;   at startup via (eeq/load-module 'eat), i.e. (require 'config-eat
;;   <this file>).  use-package defers eat to first invocation; there
;;   is no native code anywhere -- the repo clones and runs on any
;;   machine unchanged.
;;
;; DESCRIPTION
;;   eat  (NonGNU ELPA 0.9.4)  The terminal for this config: a
;;     terminal emulator written entirely in Emacs Lisp -- no C
;;     module, no libvterm, no per-machine .so hunting.  Renders
;;     complete frames per output burst; full-screen TUIs, Sixel and
;;     mouse supported; about 3x faster than term.  History: this
;;     config used eat, moved to vterm (C module) over flicker on
;;     60fps full-screen TUIs, but vterm flickered the same way (user
;;     report) -- the native-module burden bought nothing, and eat is
;;     back.  Terminfo is compiled into the package directory
;;     (eat-compile-terminfo; already done at install time).
;;
;; KEYS
;;   C-x p t    eat-project   eat in the project root (named
;;                             *<project>-eat*, reused while alive)
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package eat
  :ensure t
  :commands (eat eat-project))

(with-eval-after-load 'project
  (keymap-set project-prefix-map "t" #'eat-project))

(provide 'config-eat)
;;; config.el ends here
