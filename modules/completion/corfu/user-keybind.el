;;; user-keybind.el --- corfu hooks for custom functions -*- lexical-binding: t; -*-
;; /modules/completion/corfu/user-keybind.el
;; Loaded by estart.el.

;;; Code:

(add-hook 'prog-mode-hook #'eeq/corfu-add-backends)
(add-hook 'text-mode-hook #'eeq/corfu-add-backends)
(add-hook 'org-mode-hook #'eeq/corfu-add-backends)

;;; user-keybind.el ends here
