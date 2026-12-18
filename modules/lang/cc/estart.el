;;; estart.el --- cc module entry point -*- lexical-binding: t; -*-
;; /modules/lang/cc/estart.el
;; Loads the cc-*.el function files, then ekeybind.el.
;;
;; Order is a contract: definitions (and their hooks) first, key bindings last.
;; cc-yasnippet.el must precede cc-auto-insert.el and cc-treemacs.el
;; (both call eeq/cc-insert-snippet).

;;; Code:

(load (expand-file-name "cc-eglot.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cc-yasnippet.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cc-auto-insert.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cc-treemacs.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
