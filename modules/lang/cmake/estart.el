;;; estart.el --- cmake module entry point -*- lexical-binding: t; -*-
;; /modules/lang/cmake/estart.el
;; Loads the cmake-*.el function files, then ekeybind.el.
;;
;; Order is a contract: definitions (and their hooks) first, key bindings last.

;;; Code:

(load (expand-file-name "cmake-locate.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cmake-db.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cmake-command.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cmake-eglot.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cmake-runner.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cmake-entry.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
