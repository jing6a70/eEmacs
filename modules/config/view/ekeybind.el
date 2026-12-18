;;; ekeybind.el --- view custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/config/view/ekeybind.el
;; Loaded by estart.el.
;;
;; Only key bindings for view's custom functions live here.

;;; Code:

(declare-function view-open-init-file "view-init")

(keymap-set global-map "<f2>" #'view-open-init-file)

;;; ekeybind.el ends here
