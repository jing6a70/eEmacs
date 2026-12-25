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
;;   eat  (NonGNU ELPA 0.9.4)  The terminal engine: a terminal
;;     emulator written entirely in Emacs Lisp -- no C module, no
;;     libvterm, no per-machine .so hunting.  Renders complete
;;     frames per output burst; full-screen TUIs, Sixel and mouse
;;     supported; about 3x faster than term.  Two roles: the
;;     standalone terminal (C-x p t, *<project>-eat*), and
;;     eshell's TUI engine (eat-eshell-mode +
;;     eat-eshell-visual-command-mode, enabled on first eshell
;;     load) -- visual commands inside eshell render through eat,
;;     making eshell the single front door that still runs
;;     full-screen programs.  History: this config used eat, moved
;;     to vterm (C module) over flicker on 60fps full-screen TUIs,
;;     but vterm flickered the same way (user report) -- the
;;     native-module burden bought nothing, and eat is back.
;;     Terminfo is compiled into the package directory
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

;; eat doubles as eshell's TUI engine: with these two global modes
;; on, visual commands (opencode, htop, vim, ...) launched inside
;; eshell render through eat instead of the old flickery term -- so
;; eshell becomes the single front door and still runs full-screen
;; programs.  Trigger on esh-mode, not the eshell feature:
;; block-created eshell buffers load esh-mode directly and eshell.el
;; itself may never load; M-x eshell loads esh-mode too, so it is the
;; common denominator.  Idempotent, and keeps startup eat-free.
(declare-function eat-eshell-mode "eat")
(declare-function eat-eshell-visual-command-mode "eat")

(defun eeq/eat-eshell-engine ()
  "Use eat as eshell's terminal engine."
  (require 'eat)
  (eat-eshell-mode 1)
  (eat-eshell-visual-command-mode 1))

(with-eval-after-load 'esh-mode
  (eeq/eat-eshell-engine))

(with-eval-after-load 'project
  (keymap-set project-prefix-map "t" #'eat-project))

(provide 'config-eat)
;;; config.el ends here
