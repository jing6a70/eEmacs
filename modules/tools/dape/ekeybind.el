;;; ekeybind.el --- dape custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/tools/dape/ekeybind.el
;; Loaded by estart.el after the C-c d prefix map exists.
;;
;; The C-c d map is mostly plugin commands and lives in config.el; the one
;; custom-function key ("a") is bound here.

;;; Code:

(declare-function dape-remote "dape-remote" (program host port))

(keymap-set global-map "C-c d a" #'dape-remote)

;;; ekeybind.el ends here
