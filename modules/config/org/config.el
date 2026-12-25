;;; config.el --- org: reading defaults + eat terminal src blocks -*- lexical-binding: t; -*-
;; /modules/config/org/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... org ...)).
;;   Built-in Org tuning only -- no packages here.  The setqs run at
;;   startup, before org.el ever loads; defcustom never clobbers an
;;   already-set value, so the order is safe.  The two moving parts
;;   beyond setq: a belt-and-braces re-apply of the babel language
;;   alist after org.el's first load, and direct executor defuns that
;;   send command src blocks to the project's eat terminal (see
;;   DESCRIPTION).
;;
;; DESCRIPTION
;;   org-hide-emphasis-markers   Read **bold** / =verbatim= without
;;                               the markers on screen; they reappear
;;                               at point while editing.  The factory
;;                               default (nil, verified on Org 9.7.11)
;;                               leaves the raw stars visible in every
;;                               README and doc table.
;;   org-startup-folded          Open org files folded to the
;;                               outline, TAB enters a section.  Since
;;                               Org 9.8 the factory default is
;;                               showeverything: a 300-line doc opens
;;                               fully expanded.  Heading navigation
;;                               pairs with M-g i (consult-imenu).
;;   org-babel-load-languages    Which languages C-c C-c may execute.
;;                               Factory default is emacs-lisp only,
;;                               and that value is kept here --
;;                               dropping it kills elisp blocks
;;                               (measured).  Command languages
;;                               (zsh/bash/sh/eshell) never touch
;;                               ob-<lang>: the module's own eat
;;                               executors define their
;;                               org-babel-execute:<lang> directly.
;;                               Loading still runs through the
;;                               defcustom's :set handler
;;                               (org-babel-do-load-languages): this
;;                               Org applies the current alist at
;;                               load time even under a plain setq
;;                               (measured on 9.7.11); the explicit
;;                               deferred call re-applies it as belt
;;                               and braces.  Adding e.g. (shell . t)
;;                               would load ob-shell, whose
;;                               initialize takes the bash/sh/zsh
;;                               names back (batch execution).
;;   eat terminal blocks         C-c C-c on `#+begin_src zsh' (and
;;                               bash/sh/eshell, all aliases) runs
;;                               the body in the project's eat
;;                               terminal -- the very terminal C-x p
;;                               t opens, same *<project>-eat*
;;                               naming, plain *eat* outside
;;                               projects: a real terminal emulator
;;                               (pure Elisp, no native module)
;;                               running the user's real shell --
;;                               sudo prompts in place,
;;                               terminal-exact output, nothing
;;                               intercepted, no Emacs blocking.  The
;;                               buffer shows in a window to the
;;                               right of the org window (an existing
;;                               right-side window is used, otherwise
;;                               the split is made); no #+RESULTS: is
;;                               inserted -- the eat buffer is the
;;                               output.
;;
;; NOTES
;;   Reading tuning serves the docs-as-org workflow (the ~70 org
;;   files in this repository); agenda/capture/GTD/export are
;;   deliberately NOT configured here -- that would be a direction
;;   decision, not a default fix.
;;
;;   Babel direction: command blocks (zsh/bash/sh/eshell) run ONLY in
;;   the project's eat terminal through this module's own executors --
;;   batch ob-shell execution stays off; adding e.g. (shell . t) to
;;   the alist hands the names back.  C-c C-c still asks for
;;   confirmation (org-confirm-babel-evaluate, factory t).
;;
;;   The eat executors are plain defuns (no native hook exists for
;;   this); delete them to restore stock babel.  Sending while the
;;   terminal runs a command feeds that command's stdin -- genuine
;;   terminal semantics.  No #+RESULTS: is inserted for these blocks
;;   -- the live terminal is the output.

;;; Code:

(defvar org-hide-emphasis-markers)          ; org.el defcustom
(defvar org-startup-folded)                 ; org.el defcustom
(defvar org-babel-load-languages)           ; org.el defcustom

(setq org-hide-emphasis-markers t)
(setq org-startup-folded 'overview)

;; Babel: the alist stays at the factory value -- command languages
;; (zsh/bash/sh/eshell) are handled by this module's own eat
;; executors below, no ob-<lang> files involved.  Loading still runs
;; through the defcustom's :set handler (org-babel-do-load-languages):
;; on this Org (9.7.11, measured) org.el applies the CURRENT alist at
;; load time even when it was pre-set by plain setq; the explicit
;; deferred call below re-applies it as belt and braces (other Org
;; versions, module re-evaluated in a live session).  (emacs-lisp . t)
;; is the factory entry: dropping it kills elisp blocks (measured).
;; Adding e.g. (shell . t) would load ob-shell, whose initialize
;; would take the bash/sh/zsh names back from the eat executors.
(setq org-babel-load-languages
      '((emacs-lisp . t)))           ; factory value; command blocks go to eat (below)
(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages org-babel-load-languages))

;; `#+begin_src zsh' blocks (bash/sh/eshell alias to it): C-c C-c
;; runs the body in the project's eat terminal -- the very terminal
;; C-x p t opens, same *<project>-eat* naming (plain *eat* outside
;; projects): a real terminal emulator (pure Elisp, no native module
;; anywhere) running the user's real shell, so sudo prompts right in
;; the terminal, output is exactly what a terminal shows, nothing is
;; intercepted (no eshell builtins, no compile buffers), and Emacs
;; never blocks.  The body is yanked (bracketed-yank, multiline-safe)
;; and executed with one carriage return.  The buffer shows in a
;; window to the right of the org window (an existing right-side
;; window is used, otherwise the split is made); no #+RESULTS: is
;; inserted -- the eat buffer is the output.  eat-make restarts a
;; dead shell on its own.  These are direct defuns, not ob-<lang>
;; machinery; delete them to get stock babel back.
(declare-function project-name "project")
(declare-function eat-make "eat")
(declare-function eat-term-send-string "eat")
(declare-function eat-term-send-string-as-yank "eat")
(defvar eat-terminal)                      ; eat.el, buffer-local

(defun eeq/org-babel-src-to-eat (body params)
  "Run src-block BODY in the project's eat terminal.
Executor for zsh/bash/sh/eshell src blocks: BODY is yanked into the
terminal (bracketed-yank, multiline-safe) and executed with a
carriage return; the eat buffer shows in a window right of the org
window.  No #+RESULTS: is inserted -- the terminal is the output."
  ;; eat-make & the send functions are not autoloaded; loading eat
  ;; here is idempotent and happens once, on the first block run.
  (require 'eat)
  ;; Suppress #+RESULTS: ob-core skips insertion when result-params
  ;; contain "none" (verified on 9.7.11); nconc appends in place and
  ;; the caller's local binding shares this very list.
  (nconc (cdr (assq :result-params params)) '("none"))
  (let* ((proj (project-current nil))
         (name (if proj
                   (concat (project-name proj) "-eat")
                 "eat"))
         (buf (let ((default-directory
                     (if proj (project-root proj) default-directory)))
                (eat-make name
                          (or explicit-shell-file-name
                              (getenv "ESHELL")
                              shell-file-name)))))
    (with-current-buffer buf
      (eat-term-send-string-as-yank eat-terminal (list body))
      (eat-term-send-string eat-terminal "\r"))
    (display-buffer
     buf
     '((display-buffer-in-direction)
       (direction . right)
       (window-width . 0.45)))
    nil))

(defun org-babel-execute:zsh (body params)
  "Run the src block's BODY in the project's eat terminal (real shell)."
  (eeq/org-babel-src-to-eat body params))

(defalias 'org-babel-execute:bash 'org-babel-execute:zsh)
(defalias 'org-babel-execute:sh 'org-babel-execute:zsh)
(defalias 'org-babel-execute:eshell 'org-babel-execute:zsh)

;; em-unix hijacks the grep family (eshell/grep, egrep, fgrep,
;; agrep, rgrep, glimpse) into Emacs's grep facility: a *grep*
;; compilation buffer with its own window display (taking over the
;; layout), plus silent arg rewriting (-n -H prepended; even the
;; official eshell-plain-grep-behavior switch keeps the rewrite --
;; measured: `egrep -c ... /proc/cpuinfo' prints `/proc/cpuinfo:12'
;; instead of `12').  Unbinding the family makes grep/egrep/... run
;; the external binaries verbatim, output streaming into the eshell
;; buffer exactly like a terminal.  Babel blocks no longer use
;; eshell (they go to eat) -- this guards manual C-x p e sessions.
;; Same-class compile-buffer hijackers left as they are:
;; eshell/make, eshell/compile (apply the same recipe if they ever
;; bite).
(with-eval-after-load 'em-unix
  (dolist (sym '(eshell/grep eshell/egrep eshell/fgrep
                eshell/agrep eshell/rgrep eshell/glimpse))
    (fmakunbound sym)))

(provide 'config-org)
;;; config.el ends here
