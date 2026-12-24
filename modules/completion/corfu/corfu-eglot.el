;;; corfu-eglot.el --- corfu: eglot capf integration -*- lexical-binding: t; -*-
;; /modules/completion/corfu/corfu-eglot.el
;; Loaded by estart.el after corfu-backends.el.
;;
;; eglot puts its capf at the head of the buffer-local chain and shadows
;; snippets; these functions merge the LSP and snippet candidates and swap
;; the capf in when a buffer becomes eglot-managed.

;;; Code:

;;; Declarations

(declare-function eglot-managed-p "eglot")
(declare-function eglot-completion-at-point "eglot")
(declare-function cape-wrap-super "cape" (&rest capfs))
(declare-function eeq/corfu--tagged "corfu-backends" (label capf))
(declare-function eeq/corfu--snippets-capf "corfu-backends" ())

;;; Internal

(defun eeq/corfu--lsp-capf ()
  "clangd / language-server candidates, tagged [lsp]."
  (eeq/corfu--tagged "lsp" #'eglot-completion-at-point))

(defun eeq/corfu--eglot-snippets-capf ()
  "One capf yielding [lsp] and [jingdef] candidates in a single popup.
`cape-wrap-super' merges both collections and propagates each
candidate's annotation and exit function, so picking a snippet still
expands it.  Nil in buffers that are not eglot-managed, and when
both sides yield (each sub-capf is phantom-proof through
`eeq/corfu--tagged'), which lets [filepath]/[curbuf] take the turn."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (cape-wrap-super #'eeq/corfu--lsp-capf #'eeq/corfu--snippets-capf)))

;;; Public

(defun eeq/corfu-merge-eglot-capf ()
  "For `eglot-managed-mode-hook': stop eglot from shadowing snippets.
eglot puts its capf first in the buffer-local
`completion-at-point-functions', and the first non-nil capf wins --
so in managed buffers the popup showed only clangd's candidates and
snippet candidates never surfaced.  Swap the raw capf for
`eeq/corfu--eglot-snippets-capf'.  Idempotent (eglot re-runs the
hook on every reconnect, and the raw capf being absent means
nothing left to do); a no-op without eglot."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p)
             (memq 'eglot-completion-at-point completion-at-point-functions))
    (remove-hook 'completion-at-point-functions #'eglot-completion-at-point t)
    (add-hook 'completion-at-point-functions
              #'eeq/corfu--eglot-snippets-capf nil t)))

;;; Hooks

;; Safe before eglot ever loads: add-hook just creates the variable, and
;; eglot's defvar does not overwrite existing entries.
(add-hook 'eglot-managed-mode-hook #'eeq/corfu-merge-eglot-capf)

;;; corfu-eglot.el ends here
