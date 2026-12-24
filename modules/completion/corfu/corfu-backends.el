;;; corfu-backends.el --- corfu: fallback completion backends -*- lexical-binding: t; -*-
;; /modules/completion/corfu/corfu-backends.el
;; Loaded by estart.el.
;;
;; Every capf installed here is tagged with its source ([lsp], [orgel],
;; [jingdef], [filepath], [curbuf], [dict]); corfu shows the tag at the
;; candidate's right, so the popup answers "this completion comes from where".
;; The mode hooks that install these backends are at the bottom.

;;; Code:

;;; Declarations

(declare-function thing-at-point "thingatpt" (thing))
(declare-function yasnippet-capf "yasnippet-capf")
(declare-function cape-file "cape")
(declare-function cape-dabbrev "cape")
(declare-function cape-elisp-block "cape")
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

(defun eeq/corfu--elisp-block-capf ()
  "Elisp symbol candidates inside org/markdown code blocks, tagged [orgel].
cape-elisp-block self-gates on the org-block / markdown code face,
so outside Elisp src blocks it answers nil for the price of one
face lookup -- safe to keep at the head of the chain, where it
outranks dabbrev inside the block (whole obarray + docs instead
of only words already in the buffer)."
  (eeq/corfu--tagged "orgel" #'cape-elisp-block))

(defun eeq/corfu--snippets-capf ()
  "Snippet candidates, tagged [jingdef]."
  (eeq/corfu--tagged "jingdef" #'yasnippet-capf))

(defun eeq/corfu--files-capf ()
  "File-path candidates, tagged [filepath]."
  (eeq/corfu--tagged "filepath" #'cape-file))

(defun eeq/corfu--words-capf ()
  "Words from the current buffer, tagged [curbuf]."
  (eeq/corfu--tagged "curbuf" #'cape-dabbrev))

(defun eeq/corfu--dict-capf ()
  "Dictionary-word candidates, tagged [dict]."
  (eeq/corfu--tagged "dict" #'cape-dict))

;; [line] (cape-line, whole-line completion) is deliberately NOT in
;; the chain: its bounds span the whole line (spaces included), and a
;; session captured at a short prefix locked every further keystroke
;; into refiltering line candidates behind a sticky "No match".  Line
;; completion instead has a manual home below, routed through vertico.

(defun eeq/corfu--buffer-lines ()
  "Return this buffer's non-blank lines, trimmed, current line excluded, in order.
Trimming aligns the vertico list at the left edge and unifies lines
that only differ in indentation into a single candidate."
  (let ((cur (pos-bol)) lines)
    (save-excursion
      (goto-char (point-min))
      (while (not (eobp))
        (let* ((bol (point))
               (line (string-trim
                      (buffer-substring-no-properties bol (pos-eol)))))
          (when (and (/= bol cur)
                     (not (string-empty-p line))
                     (not (member line lines)))
            (push line lines)))
        (forward-line 1)))
    (nreverse lines)))

(defun eeq/corfu-complete-line ()
  "Pick a whole line of this buffer via vertico and insert it at point.
The candidate lines are this buffer's non-blank lines (current line
excluded), trimmed so the vertico list aligns at the left.
`completing-read' routes the pick through vertico, so orderless
applies: type any words of the target line, in any order.  The word
at point pre-fills the prompt.  RET replaces text from line start
to point with the chosen line, then reapplies the line's original
leading whitespace, so the result aligns with the column you stand
at, not with the source line's own indentation."
  (interactive)
  (let ((lines (eeq/corfu--buffer-lines)))
    (if (null lines)
        (user-error "No other lines in this buffer")
      (let* ((beg (pos-bol))
             (bod (save-excursion (goto-char beg)
                                  (skip-chars-forward " \t") (point)))
             (indent (and (> bod beg)
                          (buffer-substring-no-properties beg bod)))
             (word (or (thing-at-point 'word) ""))
             (line (completing-read "Line: " lines nil nil word)))
        (when (and line (not (string-empty-p line)))
          (delete-region beg (point))
          (when indent (insert indent))
          (insert line))))))


;;; Public

(defun eeq/corfu-add-backends ()
  "Add the non-LSP completion backends to the current buffer.
Chain order is priority (first non-nil wins):

  [orgel] 40 -> [jingdef] 50 -> [filepath] 80 -> [curbuf] 90 -> [dict] 93

[orgel] self-gates (cape-elisp-block answers only inside
org/markdown Elisp code blocks; elsewhere a nil face check, so in
C buffers it costs one text-property lookup per keystroke).
[dict] is only wired when a dictionary file exists (see
`cape-dict-file'): without it cape-dict errors, and with the
error-proofing in `eeq/corfu--tagged' it would just waste a slot in
the chain on every keystroke."
  (add-hook 'completion-at-point-functions #'eeq/corfu--elisp-block-capf 40 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--snippets-capf 50 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--files-capf 80 t)
  (add-hook 'completion-at-point-functions #'eeq/corfu--words-capf 90 t)
  (when (file-exists-p (or (bound-and-true-p cape-dict-file)
                           "/usr/share/dict/words"))
    (add-hook 'completion-at-point-functions #'eeq/corfu--dict-capf 93 t)))

;;; Hooks

(add-hook 'prog-mode-hook #'eeq/corfu-add-backends)
(add-hook 'text-mode-hook #'eeq/corfu-add-backends)
(add-hook 'org-mode-hook #'eeq/corfu-add-backends)

;;; corfu-backends.el ends here
