;;; config.el --- org: reading defaults + eshell src blocks -*- lexical-binding: t; -*-
;; /modules/config/org/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (config . (... org ...)).
;;   Built-in Org tuning only -- no packages here.  The setqs run at
;;   startup, before org.el ever loads; defcustom never clobbers an
;;   already-set value, so the order is safe.  The two moving parts
;;   beyond setq: a belt-and-braces re-apply of the babel language
;;   alist after org.el's first load, and one :override advice that
;;   reroutes eshell src blocks (see DESCRIPTION).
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
;;                               so a bash block dies with "No
;;                               org-babel-execute function for
;;                               bash!".  Value here: factory
;;                               emacs-lisp (dropping it kills elisp
;;                               blocks, measured) + eshell, the one
;;                               addition.  ob-<lang> files load via
;;                               the defcustom's :set handler
;;                               (org-babel-do-load-languages): this
;;                               Org applies the current alist at
;;                               load time even under a plain setq
;;                               (measured on 9.7.11); the explicit
;;                               deferred call re-applies it as belt
;;                               and braces.
;;   eshell src blocks           C-c C-c on `#+begin_src eshell' runs
;;                               the body in the project's eshell
;;                               buffer -- the one C-x p e opens and
;;                               reuses, plain *eshell* outside
;;                               projects -- instead of stock
;;                               ob-eshell's silent run: the buffer
;;                               shows in a window to the right of
;;                               the org window (an existing
;;                               right-side window is used, otherwise
;;                               the split is made), output scrolls
;;                               live, password prompts are
;;                               answerable in place, Emacs never
;;                               blocks, and no #+RESULTS: is
;;                               inserted -- the eshell buffer is
;;                               the output.
;;
;; NOTES
;;   Reading tuning serves the docs-as-org workflow (the ~70 org
;;   files in this repository); agenda/capture/GTD/export are
;;   deliberately NOT configured here -- that would be a direction
;;   decision, not a default fix.
;;
;;   Babel direction: command blocks run ONLY through the eshell
;;   integration -- shell languages (bash/zsh/sh) are deliberately
;;   not enabled, their blocks keep the factory error; re-enable one
;;   by adding e.g. (shell . t) to the alist.  C-c C-c still asks
;;   for confirmation (org-confirm-babel-evaluate, factory t).
;;
;;   The eshell reroute has no native hook to bind -- hence the
;;   :override advice on org-babel-execute:eshell; delete that
;;   advice-add to get stock ob-eshell back.  No #+RESULTS: is
;;   inserted for eshell blocks -- the live buffer is the output.

;;; Code:

(defvar org-hide-emphasis-markers)          ; org.el defcustom
(defvar org-startup-folded)                 ; org.el defcustom
(defvar org-babel-load-languages)           ; org.el defcustom

(setq org-hide-emphasis-markers t)
(setq org-startup-folded 'overview)

;; Babel: languages C-c C-c may execute.  Language files load via the
;; defcustom's :set handler (org-babel-do-load-languages); on this
;; Org (9.7.11, measured) org.el applies the CURRENT alist at load
;; time even when it was pre-set by plain setq -- the explicit
;; deferred call below re-applies it as belt and braces (other Org
;; versions, module re-evaluated in a live session).  (emacs-lisp . t)
;; is the factory entry: dropping it kills elisp blocks (measured);
;; the only addition is eshell.  Shell languages are deliberately
;; NOT enabled: command blocks go through the eshell integration
;; below.
(setq org-babel-load-languages
      '((emacs-lisp . t)             ; factory entry; dropping it kills elisp blocks
        (eshell . t)))               ; the one addition: blocks run in the project eshell
(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages org-babel-load-languages))

;; `#+begin_src eshell' blocks: there is no native hook for "run this
;; in a visible eshell" -- stock ob-eshell executes silently and only
;; captures the last command's output.  This :override advice instead
;; sends the body to the project's eshell buffer (the very one C-x p
;; e / project-eshell opens and reuses; plain *eshell* when the org
;; file is not in a project) and displays it in a window to the
;; right of the org window: an existing right-side window is used,
;; otherwise the split is made -- always side-by-side.  Live output,
;; password prompts answerable in place, no Emacs blocking, and no
;; #+RESULTS: inserted -- the eshell buffer is the output.  The
;; session buffer is created directly (get-buffer-create +
;; eshell-mode) because stock `eshell' would pop-to-buffer, taking
;; over the current window.  Delete this advice to get stock
;; ob-eshell back.
(declare-function project-current "project")
(declare-function project-prefixed-buffer-name "project")
(declare-function eshell-mode "eshell")
(defvar eshell-buffer-name)             ; eshell.el
(defvar eshell-last-output-end)         ; esh-mode.el
(defvar eshell-process-list)            ; esh-pro.el, buffer-local

(defun eeq/org-babel-eshell-to-project (body params)
  "Execute eshell src-block BODY in the project's eshell buffer.
:override advice for `org-babel-execute:eshell'.  The body is sent
line by line, like stock ob-eshell does; a busy eshell (running
process) refuses with `user-error' so the block is not accidentally
fed to that process's stdin.  The buffer shows in a window to the
right of the org window (reusing an existing right-side window).
No #+RESULTS: is inserted -- the live eshell buffer is the output."
  ;; Suppress #+RESULTS: ob-core skips insertion when result-params
  ;; contain "none" (verified on 9.7.11); nconc appends in place and
  ;; the caller's local binding shares this very list.
  (nconc (cdr (assq :result-params params)) '("none"))
  (let* ((proj (project-current nil))
         (name (if proj
                   (project-prefixed-buffer-name "eshell")
                 eshell-buffer-name))
         (buf (or (get-buffer name)
                  (with-current-buffer (get-buffer-create name)
                    (setq-local default-directory
                                (if proj
                                    (project-root proj)
                                  default-directory))
                    (eshell-mode)
                    (current-buffer)))))
    (with-current-buffer buf
      (when eshell-process-list
        (user-error "Eshell is busy; wait for the running command"))
      (dolist (line (split-string body "\n"))
        (goto-char eshell-last-output-end)
        (insert line)
        (eshell-send-input)))
    (display-buffer
     buf
     '((display-buffer-in-direction)
       (direction . right)
       (window-width . 0.45)))
    nil))

(advice-add 'org-babel-execute:eshell :override
            #'eeq/org-babel-eshell-to-project)

(provide 'config-org)
;;; config.el ends here
