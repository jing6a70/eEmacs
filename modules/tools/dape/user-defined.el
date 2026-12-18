;;; user-defined.el --- dape custom functions -*- lexical-binding: t; -*-
;; /modules/tools/dape/user-defined.el
;; Loaded by estart.el.

;;; Code:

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

;;; user-defined.el ends here
