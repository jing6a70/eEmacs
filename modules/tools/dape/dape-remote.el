;;; dape-remote.el --- dape: remote attach helper -*- lexical-binding: t; -*-
;; /modules/tools/dape/dape-remote.el
;; Loaded by estart.el.

;;; Code:

;;; Declarations

(declare-function dape "dape" (config &optional skip-compile))
(defvar dape-command)

;;; Public

(defun eeq/dape-remote (program host port)
  "Attach PROGRAM on HOST:PORT through the gdb-remote dape config."
  (interactive
   (list (read-file-name "Local program: " default-directory nil t)
         (read-string "Target host: " "172.16.1.101")
         (read-string "Port: " "1234")))
  (let ((dape-command (cons 'gdb-remote
                            (list :program program
                                  :target (format "%s:%s" host port)))))
    (call-interactively #'dape)))

;;; dape-remote.el ends here
