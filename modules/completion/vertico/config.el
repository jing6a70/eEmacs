;;; config.el --- Vertico: vertical minibuffer completion UI -*- lexical-binding: t; -*-
;; /modules/completion/vertico/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (completion . (vertico ...)), loaded
;;   at startup via (eeq/load-module 'vertico), i.e. (require 'config-vertico
;;   <this file>).  This file only assembles: options, bindings, hooks -- no
;;   commands are defined here.  Every option is interpreted in the module
;;   READMEs.
;;
;; DESCRIPTION
;;   vertico         Minimal vertical completion UI on top of the built-in
;;                   completion system, fully compatible with built-in commands.
;;   orderless       Matching engine: space-separated patterns, any order.
;;   marginalia      Rich annotations to the right of the candidates.
;;   consult         Search and navigation commands on completing-read.
;;   embark          Contextual actions on the current candidate.
;;   embark-consult  Live previews inside embark collect buffers.
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package vertico
  :ensure t
  :init (vertico-mode 1)
  :custom
  (vertico-count 13)
  (vertico-cycle t)
  :config
  (require 'vertico-directory)
  (keymap-set vertico-map "DEL" #'vertico-directory-delete-char)
  (keymap-set vertico-map "M-DEL" #'vertico-directory-delete-word)
  (add-hook 'rfn-eshadow-update-overlay-hook #'vertico-directory-tidy))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :init (marginalia-mode 1))

(use-package consult
  :ensure t
  :bind (("C-x b" . consult-buffer)
         ("M-y" . consult-yank-pop)
         ("M-g g" . consult-goto-line)
         ("M-g m" . consult-mark)
         ("M-g i" . consult-imenu)
         ("C-s" . consult-line)
         ("M-s r" . consult-ripgrep)
         :map minibuffer-local-map
         ("M-r" . consult-history)))

(use-package embark
  :ensure t
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim))
  :init (setq prefix-help-command #'embark-prefix-help-command))

(use-package embark-consult
  :ensure t
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;; Global completion behavior: ignore case for file/buffer/other completion.
;; Not inside any use-package because it applies to the completion system as a whole.
(setq read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t
      completion-ignore-case t)

(provide 'config-vertico)
;;; config.el ends here
