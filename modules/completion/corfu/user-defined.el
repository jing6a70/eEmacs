;;; user-defined.el --- corfu custom functions -*- lexical-binding: t; -*-
;; /modules/completion/corfu/user-defined.el
;; Loaded by estart.el.
;;
;; Every capf installed here is tagged with its source ([lsp], [snip],
;; [file], [buf]); corfu shows the tag at the candidate's right, so
;; the popup answers "this completion comes from where".

;;; Code:

(declare-function eglot-managed-p "eglot")
(declare-function eglot-completion-at-point "eglot")
(declare-function yasnippet-capf "yasnippet-capf")
(declare-function cape-file "cape")
(declare-function cape-dabbrev "cape")
(declare-function cape-wrap-super "cape" (&rest capfs))

(defun eeq/corfu--tagged (label capf)
  "Call CAPF and annotate its candidates with the source LABEL.
Appends after whatever annotation the backend itself provides (eglot
shows item details, snippets show their names); returns nil exactly
when CAPF does."
  (when-let* ((result (funcall capf)))
    (let* ((props (nthcdr 3 result))
           (own (plist-get props :annotation-function))
           (tagged (lambda (cand)
                     (concat (and own (funcall own cand))
                             (if own " " "")
                             (format "[%s]" label)))))
      `(,(nth 0 result) ,(nth 1 result) ,(nth 2 result)
        ,@(if own
              (plist-put (copy-sequence props)
                         :annotation-function tagged)
            (append props '(:annotation-function tagged)))))))

(defun eeq/corfu--lsp-capf ()
  "clangd / language-server candidates, tagged [lsp]."
  (eeq/corfu--tagged "lsp" #'eglot-completion-at-point))

(defun eeq/corfu--snippets-capf ()
  "Snippet candidates, tagged [snip]; nil when no snippet matches.
yasnippet-capf answers non-nil for any word prefix (its table is
filtered lazily) -- and being first in the chain it would win and
shadow [file]/[buf] behind an empty popup.  Template tables are
small, so checking eagerly here is cheap."
  (when-let* ((result (eeq/corfu--tagged "snip" #'yasnippet-capf)))
    (and (all-completions (buffer-substring-no-properties
                           (nth 0 result) (point))
                          (nth 2 result))
         result)))

(defun eeq/corfu--files-capf ()
  "File-path candidates, tagged [file]."
  (eeq/corfu--tagged "file" #'cape-file))

(defun eeq/corfu--words-capf ()
  "Words from the current buffer, tagged [buf]."
  (eeq/corfu--tagged "buf" #'cape-dabbrev))

(defun eeq/corfu-add-backends ()
  "Add the non-LSP completion backends to the current buffer.
Each is a thin wrapper (see `eeq/corfu--tagged') so the popup shows
where every candidate comes from."
  (add-hook 'completion-at-point-functions #'eeq/corfu--snippets-capf 50 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--files-capf 80 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--words-capf 90 t))

(defun eeq/corfu--eglot-snippets-capf ()
  "One capf yielding [lsp] and [snip] candidates in a single popup.
`cape-wrap-super' merges both collections and propagates each
candidate's annotation and exit function, so picking a snippet still
expands it.  Nil in buffers that are not eglot-managed, or when both
sides come up empty -- then [file]/[buf] get their turn instead of
losing to an empty popup.  The emptiness probe costs nothing extra:
eglot's collection caches its one LSP request, which corfu would
trigger anyway."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p))
    (when-let* ((result (cape-wrap-super #'eeq/corfu--lsp-capf
                                         #'eeq/corfu--snippets-capf)))
      (and (all-completions (buffer-substring-no-properties
                             (nth 0 result) (point))
                            (nth 2 result))
           result))))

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
