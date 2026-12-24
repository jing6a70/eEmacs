;;; ekeybind.el --- corfu custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/completion/corfu/ekeybind.el
;; Loaded by estart.el.
;;
;; Only key bindings for corfu's custom functions live here; its hooks
;; live at the bottom of corfu-backends.el and corfu-eglot.el.

;;; Code:

(declare-function eeq/corfu-complete-line "corfu-backends")
(defvar eglot-lsp-view-keymap)          ; defined by the eglot-lsp module

;; C-c l l: whole-line completion via vertico.  The corfu chain
;; deliberately carries no line backend; see `eeq/corfu-complete-line'.
;; The manifest loads corfu before lang/eglot-lsp, so wait for the
;; owner feature before reaching into its C-c l view map.
(with-eval-after-load 'config-eglot-lsp
  (keymap-set eglot-lsp-view-keymap "l" #'eeq/corfu-complete-line))

;;; ekeybind.el ends here
