;;; cc-auto-insert.el --- C/C++: auto-insert actions -*- lexical-binding: t; -*-
;; /modules/lang/cc/cc-auto-insert.el
;;
;; The actions referenced by `define-auto-insert' in config.el.  They only
;; pick a snippet key; cc-yasnippet.el does the actual expansion.

;;; Code:

(declare-function cc-insert-snippet "cc-yasnippet" (key))

(defun cc-insert-guard ()
  "auto-insert action for a fresh .h: the auto-named guard snippet."
  (cc-insert-snippet "guard"))

(defun cc-insert-wired-include ()
  "auto-insert action for a fresh .c/.cpp: include of the own header."
  (cc-insert-snippet "incw"))

;;; cc-auto-insert.el ends here
