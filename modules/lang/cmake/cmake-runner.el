;;; cmake-runner.el --- cmake: compile runner and configure follow-up -*- lexical-binding: t; -*-
;; /modules/lang/cmake/cmake-runner.el
;; Loaded by estart.el.
;;
;; Run `compile' and react to a successful configure; the compilation-finish
;; hook lives at the bottom of this file.

;;; Code:

;;; Declarations

(declare-function eeq/cmake--link-db "cmake-db" (root build))
(declare-function eeq/cmake--reconnect-eglot "cmake-eglot" (root))

;;; Variables

(defvar-local cmake--configure-root nil
  "In a compilation buffer: project being configured.
Set by `eeq/cmake--compile', consumed by `eeq/cmake--configure-finished'
when cmake finishes.  nil in every other buffer.")

(defvar-local cmake--configure-build nil
  "In a compilation buffer: build directory of `cmake--configure-root'.")

;;; Internal

(defun eeq/cmake--compile (root build command &optional configuring)
  "Run COMMAND in ROOT via `compile'.
With CONFIGURING, arm the compilation buffer: when the run finishes
successfully, `eeq/cmake--configure-finished' links the compilation
DB into ROOT and reconnects eglot sessions there."
  (let ((default-directory root))
    (let ((cbuf (compile command)))
      (when (and configuring (bufferp cbuf))
        (with-current-buffer cbuf
          (setq-local cmake--configure-root root
                      cmake--configure-build build))))))

(defun eeq/cmake--configure-finished (buf msg)
  "For `compilation-finish-functions': BUF finished with MSG.
Applies only to runs armed by `eeq/cmake--compile': on success, link
the compilation DB into the project root and reconnect eglot under
it."
  (when (and (buffer-live-p buf) (string-search "finished" msg))
    (with-current-buffer buf
      (when-let* ((root cmake--configure-root)
                  (build cmake--configure-build))
        (if (eeq/cmake--link-db root build)
            (progn
              (message "compile_commands.json ready; reconnecting eglot")
              (eeq/cmake--reconnect-eglot root))
          (display-warning
           'clangd
           "cmake finished without writing compile_commands.json; \
clangd keeps guessing flags."))))))

;;; Hooks

;; After a successful C-c m c (or the first C-c m b / C-c m t in a fresh
;; build dir): link the compilation DB, reconnect eglot in the project.
(add-hook 'compilation-finish-functions #'eeq/cmake--configure-finished)

;;; cmake-runner.el ends here
