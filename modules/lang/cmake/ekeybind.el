;;; ekeybind.el --- cmake custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/lang/cmake/ekeybind.el
;; Loaded by estart.el.
;;
;; Only key bindings for cmake's custom functions live here.

;;; Code:

(declare-function eeq/cmake-configure "cmake-entry")
(declare-function eeq/cmake-build "cmake-entry")
(declare-function eeq/cmake-test "cmake-entry")

;; C-c m: CMake prefix (which-key lists the rest after the prefix).
(keymap-set global-map "C-c m"
            (define-keymap
              "c" #'eeq/cmake-configure
              "b" #'eeq/cmake-build
              "t" #'eeq/cmake-test))

;;; ekeybind.el ends here
