;;; user-defined.el --- corfu custom functions -*- lexical-binding: t; -*-
;; /modules/completion/corfu/user-defined.el
;; Loaded by estart.el.

;;; Code:

(defun eeq/corfu-add-backends ()
  "Add non-LSP completion backends to the current buffer."
  (add-hook 'completion-at-point-functions #'yasnippet-capf 50 t)
  (add-hook 'completion-at-point-functions #'cape-file 80 t)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90 t))

;;; user-defined.el ends here
