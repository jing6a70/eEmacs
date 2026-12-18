;;; user-keybind.el --- cc hooks and custom key bindings -*- lexical-binding: t; -*-
;; /modules/lang/cc/user-keybind.el
;; Loaded by estart.el.
;; C-c . (xref-find-definitions) stays in config.el (built-in command).

;;; Code:

;; Same-module functions, defined by user-defined.el which estart.el
;; loads one step before this file; declares serve the byte-compiler.
(declare-function eeq/clangd-start "user-defined")
(declare-function eeq/eglot-switch-header "user-defined")
(declare-function eeq/c-new-module "user-defined")
(declare-function eeq/cpp-new-class "user-defined")

;; Hooks: wire eeq/clangd-start (from user-defined.el) into C-family modes.
;; The tree-sitter variants mirror eglot-server-programs' registration and
;; only exist when Emacs was built with tree-sitter (hence the fboundp).
(add-hook 'c-mode-hook #'eeq/clangd-start)
(add-hook 'c++-mode-hook #'eeq/clangd-start)
(add-hook 'objc-mode-hook #'eeq/clangd-start)
(when (fboundp 'c-ts-mode)
  (add-hook 'c-ts-mode-hook #'eeq/clangd-start)
  (add-hook 'c++-ts-mode-hook #'eeq/clangd-start))

;; F4: header <-> source switch (eeq/eglot-switch-header from user-defined.el)
(with-eval-after-load 'cc-mode
  (dolist (map '(c-mode-map c++-mode-map objc-mode-map))
    (keymap-set (symbol-value map) "<f4>" #'eeq/eglot-switch-header)))
(when (fboundp 'c-ts-mode)
  (with-eval-after-load 'c-ts-mode
    (dolist (map '(c-ts-mode-map c++-ts-mode-map))
      (when (boundp map)
        (keymap-set (symbol-value map) "<f4>" #'eeq/eglot-switch-header)))))

;; C-c l .: same switch command, mounted into the lsp module's view keymap.
;; eeq/eglot-view-keymap is defined in modules/lang/eglot-lsp/config.el; it
;; exists because config.el called (eeq/load-module 'eglot-lsp) before estart.el.
;; (defvar, not declare-function: this is a variable, not a function.)
(defvar eeq/eglot-view-keymap)
(keymap-set eeq/eglot-view-keymap "." #'eeq/eglot-switch-header)

;; C-c n: one-shot file pairs.  m = C module, c = C++ class; the
;; commands are pure orchestration -- every skeleton lives in the
;; snippet files (see user-defined.el, `eeq/cc--scaffold-pair').
(keymap-set global-map "C-c n"
            (define-keymap
              "m" #'eeq/c-new-module
              "c" #'eeq/cpp-new-class))

;;; user-keybind.el ends here
