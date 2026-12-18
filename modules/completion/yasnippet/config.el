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
;;   yasnippet  A template system: type an abbreviation, expand it into
;;              structured code with jumpable fields.  Snippets come
;;              from THIS repository only (snippets/<mode>/), one
;;              owner, no same-key duels with a third-party library;
;;              candidates surface in the corfu popup through
;;              yasnippet-capf (see the corfu module).
;;
;; KEYS
;;   C-c y      yas-insert-snippet   pick a snippet by name
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese
;;   edition.  docs/07_snippet.org -- the usage manual.

;;; Code:

(defvar yas-snippet-dirs)              ; yasnippet defcustom
(declare-function yas-global-mode "yasnippet")

(use-package yasnippet
  :ensure t
  :demand t
  :bind ("C-c y" . yas-insert-snippet)
  :config
  (make-directory (expand-file-name "snippets" user-emacs-directory) t)
  ;; This repo's snippets/ is the ONE snippet source: keys are ours,
  ;; nothing collides.  Want the ready-made collection back?  Restore
  ;; the yasnippet-snippets package (still installed in elpa/): it
  ;; appends its directory to `yas-snippet-dirs' -- but then personal
  ;; snippets sharing a key with it will duel in the popup.
  (setq yas-snippet-dirs
        (list (expand-file-name "snippets" user-emacs-directory)))
  (yas-global-mode 1))

(provide 'config-yasnippet)
;;; config.el ends here
