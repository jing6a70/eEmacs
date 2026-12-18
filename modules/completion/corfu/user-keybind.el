;;; user-keybind.el --- corfu hooks for custom functions -*- lexical-binding: t; -*-
;; /modules/completion/corfu/user-keybind.el
;; Loaded by estart.el.

;;; Code:

(add-hook 'prog-mode-hook #'eeq/corfu-add-backends)
(add-hook 'text-mode-hook #'eeq/corfu-add-backends)
(add-hook 'org-mode-hook #'eeq/corfu-add-backends)

;; When a buffer becomes eglot-managed, eglot's own capf lands at the
;; head of completion-at-point-functions and shadows snippets; swap it
;; for the merged clangd+snippets capf (eeq/corfu-merge-eglot-capf).
;; Safe before eglot ever loads: add-hook just creates the variable,
;; and eglot's defvar does not overwrite existing entries.
(add-hook 'eglot-managed-mode-hook #'eeq/corfu-merge-eglot-capf)

;;; user-keybind.el ends here
