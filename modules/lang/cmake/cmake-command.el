;;; cmake-command.el --- cmake: command strings for configure/build/test -*- lexical-binding: t; -*-
;; /modules/lang/cmake/cmake-command.el
;; Loaded by estart.el.
;;
;; What `compile' actually runs: configure, build and test command lines.

;;; Code:

;;; Variables

(defvar cmake-configure-args nil
  "Extra flags for cmake configure, as a list of strings.
Joined verbatim (no shell quoting, so ~ and $HOME expand as usual)
into `eeq/cmake--configure-command'.  Typically a cross toolchain,
paired with `cmake-arch' via .dir-locals.el:

  ((nil . ((cmake-arch . \"riscv\")
           (cmake-configure-args
            . (\"-DCMAKE_TOOLCHAIN_FILE=~/x-tools/riscv.cmake\")))))")

(put 'cmake-configure-args 'safe-local-variable
     (lambda (args) (and (listp args) (null (memq nil (mapcar #'stringp args))))))

;;; Internal

(defun eeq/cmake--configure-command (build)
  "Shell command configuring BUILD with the compilation DB exported.
`cmake-configure-args' (typically a toolchain flag, see its
docstring) is appended when set."
  (concat
   (format "cmake -B %s -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
           (shell-quote-argument build))
   (and cmake-configure-args
        (concat " " (string-join cmake-configure-args " ")))
   " ."))

(defun eeq/cmake--build-command (build &optional configuring)
  "Shell command building BUILD.
With CONFIGURING, chain the configure step in front: a fresh build
directory is configured first, which also exports the compilation DB."
  (let ((command (format "cmake --build %s" (shell-quote-argument build))))
    (if configuring
        (concat (eeq/cmake--configure-command build) " && " command)
      command)))

(defun eeq/cmake--test-command (build &optional configuring)
  "Shell command running the tests in BUILD.
With CONFIGURING, configure and build are chained in front, so the
test binaries exist before ctest runs."
  (let ((command (format "ctest --test-dir %s --output-on-failure"
                         (shell-quote-argument build))))
    (if configuring
        (concat (eeq/cmake--build-command build t) " && " command)
      command)))

;;; cmake-command.el ends here
