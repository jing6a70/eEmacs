;;; config.el --- Eglot: Emacs PolyGlot LSP client -*- lexical-binding: t; -*-
;; /modules/lang/lsp/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (lsp ...)), loaded at
;;   startup via (eeq/load-module 'lsp), i.e. (require 'config-lsp <this
;;   file>).  This file assembles options, bindings, hooks and two helper
;;   functions; every option is interpreted in the module READMEs.
;;   The per-language server wiring (clangd etc.) lives in sibling language
;;   modules (lang/cc) which call eeq/eglot-ensure-with-server.
;;
;; DESCRIPTION
;;   eglot      The built-in LSP client; this configuration pins GNU ELPA's
;;              1.26 because the built-in 1.15 needs an older jsonrpc than
;;              dape does.  On first start the missing package is installed
;;              and a restart is requested.
;;   which-key  Not required by eglot, but the C-c L / C-c l prefixes list
;;              their follow-up keys when pressed.
;;
;; KEYS
;;   C-c L      operate prefix: r rename, a actions, o imports, f format,
;;              h eldoc, e events, s shutdown, R reconnect, g xref submenu
;;   C-c l      inspect prefix: s imenu, d flymake, i inlays, r references,
;;              . header/source (bound by the cc module)
;;   C-c .      xref-find-definitions      C-c ,    xref-go-back
;;   C-c f      xref-find-references       M-9      project diagnostics
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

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
         "已安装 GNU ELPA 的 eglot 1.26, 重启 Emacs 后生效(内置 1.15 与 jsonrpc 1.0.30 不兼容)"))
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

(defun eeq/add-exec-path (dir)
  "Prepend user bin DIR to `exec-path' and the $PATH environment."
  (setq dir (expand-file-name dir))
  (when (and (file-directory-p dir)
             (not (member dir exec-path)))
    (setq exec-path (cons dir exec-path))
    (setenv "PATH" (concat dir path-separator (getenv "PATH")))))

(defun eeq/eglot-ensure-with-server (server install-hint)
  "Start Eglot when SERVER is in PATH; otherwise warn with INSTALL-HINT.
Keeps one missing language server from breaking the others."
  (if (executable-find server)
      (eglot-ensure)
    (display-warning
     'eglot
     (format "%s not found in PATH; LSP disabled for this buffer.\n  %s"
             server install-hint))))

(provide 'config-lsp)
;;; config.el ends here
