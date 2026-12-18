;;; config.el --- eglot: Emacs PolyGlot LSP client -*- lexical-binding: t; -*-
;; /modules/lang/lsp/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (lsp ...)).
;;   use-package and keymaps here; custom functions in user-defined.el,
;;   both loaded via estart.el.

;;; Code:

(setq read-process-output-max (* 1024 1024))

(use-package which-key
  :ensure t
  :init (which-key-mode 1))

(unless (package-installed-p 'eglot '(1 26))
  (condition-case err
      (progn
        (package-refresh-contents)
        (let ((desc (cadr (assq 'eglot package-archive-contents))))
          (when desc (package-install desc)))
        (display-warning
         'eglot
         "Installed eglot 1.26 from GNU ELPA; restart Emacs to activate (built-in 1.15 is incompatible with jsonrpc 1.0.30)"))
    (error (display-warning
            'eglot (format "eglot 1.26 from GNU ELPA install failed: %S" err)))))

(use-package eglot
  :ensure nil
  :commands (eglot eglot-ensure)
  :init
  (setq eglot-autoshutdown t
        eglot-send-changes-idle-time 0.5
        eglot-extend-to-xref t))

(defvar eeq/eglot-keymap
  (define-keymap
    "r" 'eglot-rename
    "a" 'eglot-code-actions
    "o" 'eglot-code-action-organize-imports
    "f" 'eglot-format-buffer
    "h" 'eldoc-doc-buffer
    "e" 'eglot-events-buffer
    "s" 'eglot-shutdown
    "R" 'eglot-reconnect
    "g" (define-keymap
          "g" 'xref-find-definitions
          "d" 'eglot-find-declaration
          "i" 'eglot-find-implementation
          "t" 'eglot-find-typeDefinition
          "r" 'xref-find-references
          "a" 'xref-find-apropos)))

(defvar eeq/eglot-view-keymap
  (define-keymap
    "s" 'consult-imenu
    "d" 'consult-flymake
    "i" 'eglot-inlay-hints-mode
    "r" 'xref-find-references))

(keymap-set global-map "C-c L" eeq/eglot-keymap)
(keymap-set global-map "C-c l" eeq/eglot-view-keymap)
(keymap-set global-map "M-9" 'flymake-show-project-diagnostics)
(keymap-set global-map "C-c ." 'xref-find-definitions)
(keymap-set global-map "C-c ," 'xref-go-back)
(keymap-set global-map "C-c f" 'xref-find-references)

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-lsp)
;;; config.el ends here
