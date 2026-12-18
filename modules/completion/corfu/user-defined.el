;;; user-defined.el --- corfu custom functions -*- lexical-binding: t; -*-
;; /modules/completion/corfu/user-defined.el
;; Loaded by estart.el.

;;; Code:

(declare-function eglot-managed-p "eglot")
(declare-function eglot-completion-at-point "eglot")
(declare-function yasnippet-capf "yasnippet-capf")
(declare-function cape-file "cape")
(declare-function cape-dabbrev "cape")
(declare-function cape-wrap-super "cape" (&rest capfs))

(defun eeq/corfu-add-backends ()
  "Add non-LSP completion backends to the current buffer."
  (add-hook 'completion-at-point-functions #'yasnippet-capf 50 t)
  (add-hook 'completion-at-point-functions #'cape-file 80 t)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90 t))

(defun eeq/corfu--eglot-snippets-capf ()
  "One capf yielding clangd candidates *and* snippet candidates.
`cape-wrap-super' merges both collections into a single popup and
propagates each candidate's annotation and exit function (so picking
a snippet still expands it).  Nil in buffers that are not
eglot-managed, where the plain `yasnippet-capf' installed by
`eeq/corfu-add-backends' takes over."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (cape-wrap-super #'eglot-completion-at-point #'yasnippet-capf)))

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

;;; user-defined.el ends here
