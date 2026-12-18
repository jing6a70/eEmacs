;;; user-keybind.el --- cc hooks and custom key bindings -*- lexical-binding: t; -*-
;; /modules/lang/cc/user-keybind.el
;; Loaded by estart.el.
;; C-c . (xref-find-definitions) stays in config.el (built-in command).

;;; Code:

;; Hooks: wire eeq/clangd-start (from user-defined.el) into C-family modes
(add-hook 'c-mode-hook #'eeq/clangd-start)
(add-hook 'c++-mode-hook #'eeq/clangd-start)
(add-hook 'objc-mode-hook #'eeq/clangd-start)

;; F4: header <-> source switch (eeq/eglot-switch-header from user-defined.el)
(with-eval-after-load 'cc-mode
  (dolist (map '(c-mode-map c++-mode-map objc-mode-map))
    (keymap-set (symbol-value map) "<f4>" #'eeq/eglot-switch-header)))

;; C-c l .: same switch command, mounted into the lsp module's view keymap.
;; eeq/eglot-view-keymap is defined in modules/lang/lsp/config.el;
;; it exists because config.el called (eeq/load-module 'lsp) before estart.el.
(declare-function eeq/eglot-view-keymap "config-lsp")
(keymap-set eeq/eglot-view-keymap "." #'eeq/eglot-switch-header)

;;; user-keybind.el ends here
