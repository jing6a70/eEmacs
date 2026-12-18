;;; cc-yasnippet.el --- C/C++: yasnippet snippet dispatcher -*- lexical-binding: t; -*-
;; /modules/lang/cc/cc-yasnippet.el
;;
;; Template CONTENT lives in plain snippet files (snippets/c-mode/); this
;; file only finds one by key and expands it.  The auto-insert actions in
;; cc-auto-insert.el and the C++ class flow both call this dispatcher.

;;; Code:

;;; Declarations

(declare-function yas--all-templates "yasnippet" (tables))
(declare-function yas--get-snippet-tables "yasnippet" (&optional mode))
(declare-function yas--template-key "yasnippet" (template))
(declare-function yas--template-content "yasnippet" (template))
(declare-function yas-expand-snippet "yasnippet" (snippet &optional expand-env))

;;; Public

(defun eeq/cc-insert-snippet (key)
  "Expand the current major mode's snippet named KEY, no-op if none.
The auto-insert actions and the C++ class creation flow call this
dispatcher; the file's skeleton comes from a plain template file under
snippets/, never from lisp strings."
  (catch 'done
    (dolist (template (yas--all-templates
                       (yas--get-snippet-tables major-mode)))
      (when (equal key (yas--template-key template))
        (yas-expand-snippet (yas--template-content template))
        (throw 'done t)))))

;;; cc-yasnippet.el ends here
