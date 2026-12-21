;;; estart.el --- cc module entry point -*- lexical-binding: t; -*-
;; /modules/lang/cc/estart.el
;; Loads the cc-*.el function files, then ekeybind.el.
;;
;; Order is a contract: definitions (and their hooks) first, key bindings
;; last.  cc-yasnippet.el must precede cc-auto-insert.el and cc-treemacs.el
;; (the C++ skeleton hooks call eeq/cc-insert-snippet).  The treemacs/
;; class files are pure definitions (load order irrelevant among them,
;; enforced anyway by their sibling requires); cc-treemacs.el is the
;; assembly: singletons, commands, menu, the deferred treemacs hook.

;;; Code:

(load (expand-file-name "cc-eglot.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cc-yasnippet.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cc-auto-insert.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "treemacs/cc-treemacs-com.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "treemacs/cc-treemacs-clang.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "treemacs/cc-treemacs-cpp.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "cc-treemacs.el"
                        (file-name-directory load-file-name)))
(load (expand-file-name "ekeybind.el"
                        (file-name-directory load-file-name)))

;;; estart.el ends here
