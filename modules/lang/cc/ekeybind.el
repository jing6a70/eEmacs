;;; ekeybind.el --- cc custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/lang/cc/ekeybind.el
;; Loaded by estart.el after the cc-*.el function files.
;;
;; Only key bindings for cc's custom functions live here.  Mode hooks live
;; at the bottom of the implementing file (cc-eglot.el); extension-point
;; registrations live at the bottom of theirs (cc-treemacs.el).  Keys for
;; built-in commands stay in config.el.

;;; Code:

(declare-function eeq/cc-eglot-switch-header "cc-eglot")
(defvar eglot-lsp-view-keymap)          ; defined by the eglot-lsp module

;; F4: header <-> source switch.
(with-eval-after-load 'cc-mode
  (dolist (map '(c-mode-map c++-mode-map objc-mode-map))
    (keymap-set (symbol-value map) "<f4>" #'eeq/cc-eglot-switch-header)))
(when (fboundp 'c-ts-mode)
  (with-eval-after-load 'c-ts-mode
    (dolist (map '(c-ts-mode-map c++-ts-mode-map))
      (when (boundp map)
        (keymap-set (symbol-value map) "<f4>" #'eeq/cc-eglot-switch-header)))))

;; C-c l .: the same switch command, mounted into the lsp module's view map.
(keymap-set eglot-lsp-view-keymap "." #'eeq/cc-eglot-switch-header)

;;; ekeybind.el ends here
