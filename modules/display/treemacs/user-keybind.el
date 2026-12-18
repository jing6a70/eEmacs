;;; user-keybind.el --- treemacs hooks for custom functions -*- lexical-binding: t; -*-
;; /modules/display/treemacs/user-keybind.el
;; Loaded by estart.el.
;; C-c t / C-c T are in use-package :bind (config.el) for deferred loading.

;;; Code:

(add-hook 'treemacs-post-buffer-init-hook #'eeq/treemacs-sync-project-el)

;;; user-keybind.el ends here
