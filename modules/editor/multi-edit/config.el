;;; config.el --- Multi-edit: iedit and occur-edit -*- lexical-binding: t; -*-
;; /modules/editor/multi-edit/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (editor . (multi-edit ...)), loaded
;;   at startup via (eeq/load-module 'multi-edit), i.e. (require
;;   'config-multi-edit <this file>).  This file assembles options, bindings
;;   and one custom command; every option is interpreted in the module READMEs.
;;
;; DESCRIPTION
;;   iedit    Rename a symbol everywhere at once: all occurrences of the
;;            thing at point light up and edit in sync, a single overlay.
;;   occur    Edit matched lines as plain text: occurrences of the symbol at
;;            point are listed in *Occur*, which is switched to occur-edit
;;            right away; edits propagate to the source buffer live.
;;
;; KEYS
;;   C-c s    iedit-mode                symbol at point, everywhere in sync
;;   C-c s    iedit-mode-from-isearch   the same, from inside isearch
;;   C-c e    eeq/occur-edit-symbol      symbol at point, matched lines listed
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package iedit
  :ensure t
  :custom
  (iedit-toggle-key-default nil)
  :config
  (keymap-set global-map "C-c s" #'iedit-mode)
  (keymap-set isearch-mode-map "C-c s" #'iedit-mode-from-isearch))

(defun eeq/occur-edit-symbol ()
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

(keymap-set global-map "C-c e" #'eeq/occur-edit-symbol)

(provide 'config-multi-edit)
;;; config.el ends here
