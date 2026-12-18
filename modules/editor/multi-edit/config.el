;;; config.el --- multi-edit: iedit and occur-edit -*- lexical-binding: t; -*-
;; /modules/editor/multi-edit/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (editor . (multi-edit ...)).
;;   use-package and options here; custom functions in user-defined.el,
;;   key bindings in user-keybind.el, both loaded via estart.el.

;;; Code:

(use-package iedit
  :ensure t
  :custom
  (iedit-toggle-key-default nil)
  :config
  (keymap-set global-map "C-c s" #'iedit-mode)
  (keymap-set isearch-mode-map "C-c s" #'iedit-mode-from-isearch))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-multi-edit)
;;; config.el ends here
