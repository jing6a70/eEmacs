;;; cc-auto-insert.el --- C/C++: auto-insert actions -*- lexical-binding: t; -*-
;; /modules/lang/cc/cc-auto-insert.el
;;
;; The actions referenced by `define-auto-insert' in config.el.  They only
;; pick a snippet key; cc-yasnippet.el does the actual expansion.

;;; Code:

;;; Declarations

(declare-function eeq/cc-insert-snippet "cc-yasnippet" (key))

;;; Public

(defun eeq/cc-insert-guard ()
  "auto-insert action for a fresh .h: the auto-named guard snippet."
  (eeq/cc-insert-snippet "cstd_preprocessor_guard_c90"))

(defun eeq/cc-insert-wired-include ()
  "auto-insert action for a fresh .c/.cpp: include of the own header."
  (eeq/cc-insert-snippet "incw"))

;;; cc-auto-insert.el ends here
