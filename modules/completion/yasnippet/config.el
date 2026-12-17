;;; config.el --- YASnippet: template expansion -*- lexical-binding: t; -*-
;; /modules/completion/yasnippet/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (completion . (yasnippet ...)),
;;   loaded at startup via (eeq/load-module 'yasnippet), i.e. (require
;;   'config-yasnippet <this file>).  This file only assembles: options,
;;   bindings, hooks -- no commands are defined here.
;;
;; DESCRIPTION
;;   yasnippet           A template system: type an abbreviation, expand it
;;                       into structured code with jumpable fields.
;;   yasnippet-snippets  A ready-made snippet library per major mode.
;;   Candidates are surfaced in the corfu popup through yasnippet-capf
;;   (see the corfu module); TAB stays reserved for indentation.
;;
;; KEYS
;;   C-c y      yas-insert-snippet   pick a snippet by name
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package yasnippet
  :ensure t
  :demand t
  :bind ("C-c y" . yas-insert-snippet)
  :config
  (make-directory (expand-file-name "snippets" user-emacs-directory) t)
  (yas-global-mode 1))

(use-package yasnippet-snippets
  :ensure t
  :after yasnippet
  :demand t)

(provide 'config-yasnippet)
;;; config.el ends here
