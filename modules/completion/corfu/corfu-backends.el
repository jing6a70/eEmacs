;;; corfu-backends.el --- corfu: fallback completion backends -*- lexical-binding: t; -*-
;; /modules/completion/corfu/corfu-backends.el
;; Loaded by estart.el.
;;
;; Every capf installed here is tagged with its source ([lsp], [snip],
;; [file], [buf]); corfu shows the tag at the candidate's right, so
;; the popup answers "this completion comes from where".
;; The mode hooks that install these backends are at the bottom.

;;; Code:

;;; Declarations

(declare-function yasnippet-capf "yasnippet-capf")
(declare-function cape-file "cape")
(declare-function cape-dabbrev "cape")
(declare-function cape-line "cape")
(declare-function cape-dict "cape")
(defvar cape-dict-file)

;;; Internal

(defun eeq/corfu--tagged (label capf)
  "Call CAPF and annotate its candidates with the source LABEL.
Appends after whatever annotation the backend itself provides
(eglot shows item details, snippets show their names).  Three
properties make the chain trustworthy, all enforced here:

  * no phantom wins: return nil unless the collection actually has
    candidates -- lazy tables (cape, yasnippet) report success with
    empty collections, which would win the chain behind an empty
    popup and starve every deeper backend;
  * a failing backend yields its turn instead of killing the chain
    (missing dictionary file, remote hiccup, ...);
  * probing is free: eglot's lazy request is cached after the first
    collection, a request corfu would trigger anyway."
  (when-let* ((result (condition-case nil (funcall capf) (error nil)))
              (_ (and (listp result) (> (length result) 2))))
    (let* ((props (nthcdr 3 result))
           (own (plist-get props :annotation-function))
           (tagged (lambda (cand)
                     (concat (and own (funcall own cand))
                             (if own " " "")
                             (format "[%s]" label)))))
      (when (all-completions (buffer-substring-no-properties
                              (nth 0 result) (point))
                             (nth 2 result))
        `(,(nth 0 result) ,(nth 1 result) ,(nth 2 result)
          ,@(if own
                (plist-put (copy-sequence props)
                           :annotation-function tagged)
              ;; (list ...), not a quoted literal: the plist must hold
              ;; the closure, not the symbol `tagged'.
              (append props (list :annotation-function tagged))))))))

(defun eeq/corfu--snippets-capf ()
  "Snippet candidates, tagged [snip]."
  (eeq/corfu--tagged "snip" #'yasnippet-capf))

(defun eeq/corfu--files-capf ()
  "File-path candidates, tagged [file]."
  (eeq/corfu--tagged "file" #'cape-file))

(defun eeq/corfu--words-capf ()
  "Words from the current buffer, tagged [buf]."
  (eeq/corfu--tagged "buf" #'cape-dabbrev))

(defconst eeq/corfu--line-min-word 5
  "Minimum abbreviation length before [line] may offer candidates.
See `eeq/corfu--lines-capf' for why the gate exists.")

(defun eeq/corfu--lines-capf ()
  "Whole-line candidates from this buffer, tagged [line].
Sits BEFORE dabbrev on purpose: every word of a buffer line is
also a dabbrev match, so a line backend behind dabbrev would
never fire at all.
Gated by `eeq/corfu--line-min-word': cape-line's bounds span the
whole line, spaces included, so a capture while the typed
abbreviation is still short (no snippet/LSP match yet) locks the
Corfu session onto line candidates -- further keystrokes only
refilter them, and the drained popup shows a sticky \"No match\"
because the captured line-prefix spaces trip corfu's separator
check.  Behind the gate, [line] still serves real whole-line
completion, whose word under point is long."
  (let ((word-beg (save-excursion (skip-syntax-backward "w_") (point))))
    (when (>= (- (point) word-beg) eeq/corfu--line-min-word)
      (eeq/corfu--tagged "line" #'cape-line))))

(defun eeq/corfu--dict-capf ()
  "Dictionary-word candidates, tagged [dict]."
  (eeq/corfu--tagged "dict" #'cape-dict))

;;; Public

(defun eeq/corfu-add-backends ()
  "Add the non-LSP completion backends to the current buffer.
Chain order is priority (first non-nil wins):

  [snip] 50 -> [file] 80 -> [line] 88 -> [buf] 90 -> [dict] 93

[dict] is only wired when a dictionary file exists (see
`cape-dict-file'): without it cape-dict errors, and with the
error-proofing in `eeq/corfu--tagged' it would just waste a slot in
the chain on every keystroke."
  (add-hook 'completion-at-point-functions #'eeq/corfu--snippets-capf 50 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--files-capf 80 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--lines-capf 88 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--words-capf 90 t)
  (when (file-exists-p (or (bound-and-true-p cape-dict-file)
                           "/usr/share/dict/words"))
    (add-hook 'completion-at-point-functions #'eeq/corfu--dict-capf 93 t)))

;;; Hooks

(add-hook 'prog-mode-hook #'eeq/corfu-add-backends)
(add-hook 'text-mode-hook #'eeq/corfu-add-backends)
(add-hook 'org-mode-hook #'eeq/corfu-add-backends)

;;; corfu-backends.el ends here
