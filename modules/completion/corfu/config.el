;;; config.el --- Corfu: in-buffer completion popup -*- lexical-binding: t; -*-
;; /modules/completion/corfu/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (completion . (corfu ...)), loaded
;;   at startup via (eeq/load-module 'corfu), i.e. (require 'config-corfu
;;   <this file>).  This file assembles options, bindings and hooks, plus one
;;   helper function; every option is interpreted in the module READMEs.
;;
;; DESCRIPTION
;;   corfu          Minimal in-buffer completion popup, the counterpart of the
;;                  Vertico minibuffer UI.
;;   cape           Extra completion backends: file names, current-buffer words.
;;   yasnippet-capf Snippet candidates as a completion backend.
;;   Ordering/matching of candidates is governed by the vertico module.
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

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

(defun eeq/corfu-add-backends ()
  "Add non-LSP completion backends to the current buffer."
  (add-hook 'completion-at-point-functions #'yasnippet-capf 50 t)
  (add-hook 'completion-at-point-functions #'cape-file 80 t)
  (add-hook 'completion-at-point-functions #'cape-dabbrev 90 t))

(use-package cape
  :ensure t
  :after corfu
  :config
  (add-hook 'prog-mode-hook #'eeq/corfu-add-backends)
  (add-hook 'text-mode-hook #'eeq/corfu-add-backends)
  (add-hook 'org-mode-hook #'eeq/corfu-add-backends))

(use-package yasnippet-capf
  :ensure t
  :after yasnippet)

(provide 'config-corfu)
;;; config.el ends here
