;;; config.el --- corfu: in-buffer completion popup -*- lexical-binding: t; -*-
;; /modules/completion/corfu/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (completion . (corfu ...)).
;;   use-package and options here; custom functions live in corfu-backends.el /
;;   corfu-eglot.el, hooks sit at their bottoms, key bindings in ekeybind.el,
;;   all loaded via estart.el.

;;; Code:

(use-package corfu
  :ensure t
  :init (global-corfu-mode 1)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.25)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-popupinfo-delay '(0.6 . 0.4))
  :config
  (corfu-popupinfo-mode 1))

(use-package cape
  :ensure t
  :after corfu)

(use-package yasnippet-capf
  :ensure t
  :after yasnippet)

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-corfu)
;;; config.el ends here
