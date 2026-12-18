;;; ekeybind.el --- cmake custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/lang/cmake/ekeybind.el
;; Loaded by estart.el.
;;
;; Only key bindings for cmake's custom functions live here.

;;; Code:

(declare-function cmake-configure "cmake-entry")
(declare-function cmake-build "cmake-entry")
(declare-function cmake-test "cmake-entry")

;; C-c m: CMake prefix (which-key lists the rest after the prefix).
(keymap-set global-map "C-c m"
            (define-keymap
              "c" #'cmake-configure
              "b" #'cmake-build
              "t" #'cmake-test))

;;; ekeybind.el ends here
