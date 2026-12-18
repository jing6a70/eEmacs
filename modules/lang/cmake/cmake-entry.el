;;; cmake-entry.el --- cmake: hook body and C-c m commands -*- lexical-binding: t; -*-
;; /modules/lang/cmake/cmake-entry.el
;; Loaded by estart.el.
;;
;; The user-facing entry points and the mode hooks that attach the module.

;;; Code:

(declare-function cmake--root "cmake-locate" ())
(declare-function cmake--root-or-error "cmake-locate" ())
(declare-function cmake--build-dir "cmake-locate" (root))
(declare-function cmake--configured-p "cmake-locate" (build))
(declare-function cmake--ensure-db "cmake-db" (root))
(declare-function cmake--configure-command "cmake-command" (build))
(declare-function cmake--build-command "cmake-command"
                  (build &optional configuring))
(declare-function cmake--test-command "cmake-command"
                  (build &optional configuring))
(declare-function cmake--compile "cmake-runner"
                  (root build command &optional configuring))

(defun cmake-setup-buffer ()
  "CMake preflight for the current buffer (hook body; never signals).
In a CMake project: default `compile-command' to `cmake --build' so
`M-x compile', `M-x recompile' and `C-x p c' just work, then make the
compilation DB visible to clangd.  Buffers outside any CMake project
are untouched."
  (ignore-errors
    (when-let* ((root (cmake--root)))
      (let ((build (cmake--build-dir root)))
        (setq-local compile-command
                    (cmake--build-command
                     build (not (cmake--configured-p build))))
        (cmake--ensure-db root)))))

(defun cmake-configure ()
  "Configure the CMake project, exporting the compilation DB for clangd.
Runs cmake -B <build> with CMAKE_EXPORT_COMPILE_COMMANDS=ON; on
success the DB is linked into the project root and eglot sessions
under it reconnect.  Safe to re-run after editing CMakeLists.txt:
cmake reconfigures in place, and the fresh DB replaces a stale link."
  (interactive)
  (let* ((root (cmake--root-or-error))
         (build (cmake--build-dir root)))
    (cmake--compile root build (cmake--configure-command build) t)))

(defun cmake-build ()
  "Build the CMake project.
A build directory without a cache is configured first, which also
exports the compilation DB."
  (interactive)
  (let* ((root (cmake--root-or-error))
         (build (cmake--build-dir root))
         (configuring (not (cmake--configured-p build))))
    (cmake--compile root build
                    (cmake--build-command build configuring)
                    configuring)))

(defun cmake-test ()
  "Run the tests of the CMake project with ctest.
A build directory without a cache is configured and built first."
  (interactive)
  (let* ((root (cmake--root-or-error))
         (build (cmake--build-dir root))
         (configuring (not (cmake--configured-p build))))
    (cmake--compile root build
                    (cmake--test-command build configuring)
                    configuring)))

;;; Hooks

;; The cmake module attaches itself -- no language module knows about it.
(add-hook 'c-mode-hook #'cmake-setup-buffer)
(add-hook 'c++-mode-hook #'cmake-setup-buffer)
(add-hook 'objc-mode-hook #'cmake-setup-buffer)
(add-hook 'cmake-mode-hook #'cmake-setup-buffer)
(when (fboundp 'c-ts-mode)
  (add-hook 'c-ts-mode-hook #'cmake-setup-buffer)
  (add-hook 'c++-ts-mode-hook #'cmake-setup-buffer))

;;; cmake-entry.el ends here
