;;; config.el --- cmake: build glue for git + cmake C projects -*- lexical-binding: t; -*-
;; /modules/lang/cmake/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (eglot-lsp cmake cc)).
;;   use-package here; custom functions are split across cmake-locate.el /
;;   cmake-db.el / cmake-command.el / cmake-runner.el / cmake-eglot.el /
;;   cmake-entry.el; hooks sit at those files' bottoms; key bindings live
;;   in ekeybind.el; all loaded via estart.el.
;;
;; DESCRIPTION
;;   The git + cmake workflow needs three things no language module
;;   should carry: a compilation DB clangd can actually find
;;   (compile_commands.json linked into the project root), a
;;   build-oriented default for M-x compile / C-x p c, and one-key
;;   build / test.  This module hooks itself into C-family modes and
;;   no-ops outside CMake projects, so language modules (cc today,
;;   go / rust later) stay completely ignorant of it.  git itself is
;;   magit's business (tools/magit).
;;
;; KEYS
;;   C-c m c    eeq/cmake-configure   cmake -B build (exports the DB)
;;   C-c m b    eeq/cmake-build       cmake --build build
;;   C-c m t    eeq/cmake-test        ctest --output-on-failure

;;; Code:

(use-package cmake-mode
  :ensure t
  :mode (("CMakeLists\\.txt\\'" . cmake-mode)
         ("\\.cmake\\'" . cmake-mode)))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-cmake)
;;; config.el ends here
