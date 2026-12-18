;;; ekeybind.el --- multi-edit custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/editor/multi-edit/ekeybind.el
;; Loaded by estart.el.
;;
;; Only key bindings for multi-edit's custom functions live here.

;;; Code:

(declare-function eeq/multi-edit-occur-edit-symbol "multi-edit-occur")

(keymap-set global-map "C-c e" #'eeq/multi-edit-occur-edit-symbol)

;;; ekeybind.el ends here
