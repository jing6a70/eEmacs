;;; user-keybind.el --- cmake hooks and custom key bindings -*- lexical-binding: t; -*-
;; /modules/lang/cmake/user-keybind.el
;; Loaded by estart.el.

;;; Code:

;; Same-module functions, defined by user-defined.el which estart.el
;; loads one step before this file; declares serve the byte-compiler.
(declare-function eeq/cmake-setup-buffer "user-defined")
(declare-function eeq/cmake--configure-finished "user-defined" (buf msg))
(declare-function eeq/cmake-configure "user-defined")
(declare-function eeq/cmake-build "user-defined")
(declare-function eeq/cmake-test "user-defined")

;; Hooks: the cmake module attaches itself -- no language module knows
;; about it.  Buffers outside CMake projects cost one stat (the
;; CMakeLists.txt probe) and are otherwise untouched.
(add-hook 'c-mode-hook #'eeq/cmake-setup-buffer)
(add-hook 'c++-mode-hook #'eeq/cmake-setup-buffer)
(add-hook 'objc-mode-hook #'eeq/cmake-setup-buffer)
(add-hook 'cmake-mode-hook #'eeq/cmake-setup-buffer)
(when (fboundp 'c-ts-mode)
  (add-hook 'c-ts-mode-hook #'eeq/cmake-setup-buffer)
  (add-hook 'c++-ts-mode-hook #'eeq/cmake-setup-buffer))

;; After a successful C-c m c (or the first C-c m b / C-c m t in a fresh
;; build dir): link the compilation DB, reconnect eglot in the project.
(add-hook 'compilation-finish-functions #'eeq/cmake--configure-finished)

;; C-c m: CMake prefix (functions from user-defined.el, loaded earlier
;; by estart.el; which-key lists the rest after the prefix).
(keymap-set global-map "C-c m"
            (define-keymap
              "c" #'eeq/cmake-configure
              "b" #'eeq/cmake-build
              "t" #'eeq/cmake-test))

;;; user-keybind.el ends here
