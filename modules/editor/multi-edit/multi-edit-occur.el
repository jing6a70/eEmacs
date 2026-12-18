;;; multi-edit-occur.el --- multi-edit: edit all occurrences of a symbol -*- lexical-binding: t; -*-
;; /modules/editor/multi-edit/multi-edit-occur.el
;; Loaded by estart.el.

;;; Code:

;;; Public

(defun eeq/multi-edit-occur-edit-symbol ()
  "List all occurrences of the symbol at point and edit them in place."
  (interactive)
  (let ((symbol (thing-at-point 'symbol t)))
    (unless symbol
      (user-error "No symbol at point"))
    (occur (concat "\\_<" (regexp-quote symbol) "\\_>"))
    (when-let* ((buf (get-buffer "*Occur*")))
      (with-current-buffer buf
        (when (derived-mode-p 'occur-mode)
          (occur-edit-mode)))
      (pop-to-buffer buf))))

;;; multi-edit-occur.el ends here
