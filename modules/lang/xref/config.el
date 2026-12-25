;;; config.el --- xref: jump families in the right-click context menu -*- lexical-binding: t; -*-
;; /modules/lang/xref/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (... xref)).
;;
;; DESCRIPTION
;;   Jump families as TOP-LEVEL submenus of the plain right-click
;;   context menu (context-menu-mode, modules/config/msb) -- "xref"
;;   (the built-in jump commands) and "eglot" (eglot-specific finds
;;   and hierarchies), deliberately NOT in the menu bar / the
;;   C-mouse-3 whole-bar popup.  Entries mirror the live bindings:
;;   the xref family mirrors C-c x, the eglot family the flattened C-c l letters plus
;;   the two hierarchy commands; :keys annotations show the binding
;;   beside every item; eglot-only items are :enable-guarded on
;;   `eglot--managed-mode'.  Error cycling (C-c l n/p) stays out
;;   on purpose: diagnostics, not symbol navigation.  The C-c l /
;;   C-c x keymaps are untouched.  Adding a family = one more cons in
;;   `eeq/xref-menu-groups'.
;;
;; NOTES
;;   Removal = drop the manifest entry + this directory.

;;; Code:

(declare-function eglot-find-declaration "eglot")
(declare-function eglot-find-implementation "eglot")
(declare-function eglot-find-typeDefinition "eglot")
(declare-function eglot-show-call-hierarchy "eglot")
(declare-function eglot-show-type-hierarchy "eglot")
(defvar eglot--managed-mode)

(defvar eeq/xref-menu-groups
  (list
   ;; xref family: the built-in xref commands
   (cons "xref"
         (let ((xref (make-sparse-keymap)))
           (define-key xref [jump-def]
             '(menu-item "Find Definitions" xref-find-definitions :keys "C-c x d"))
           (define-key xref [jump-def-other]
             '(menu-item "Find Definitions In Other Window" xref-find-definitions-other-window
                         :keys "C-c x D"))
           (define-key xref [jump-back]
             '(menu-item "Go Back" xref-go-back :keys "C-c x n"))
           (define-key xref [jump-fwd]
             '(menu-item "Go Forward" xref-go-forward :keys "C-c x p"))
           (define-key xref [sep-queries] '(menu-item "--" nil))
           (define-key xref [jump-refs]
             '(menu-item "Find References" xref-find-references :keys "C-c x f"))
           (define-key xref [jump-apropos]
             '(menu-item "Find All References" xref-find-apropos :keys "C-c x F"))
           ;; sparse keymaps PREPEND each define-key, and menus render
           ;; in list order -- reverse the bindings so the menu shows
           ;; items in the order written above
           (setcdr xref (nreverse (cdr xref)))
           xref))
   ;; eglot family: eglot-specific finds + hierarchies
   (cons "eglot"
         (let ((eglot (make-sparse-keymap)))
           (define-key eglot [jump-decl]
             '(menu-item "Find Declaration" eglot-find-declaration :keys "C-c l d"
                         :enable (bound-and-true-p eglot--managed-mode)))
           (define-key eglot [jump-impl]
             '(menu-item "Find vtable Implementation" eglot-find-implementation :keys "C-c l i"
                         :enable (bound-and-true-p eglot--managed-mode)))
           (define-key eglot [jump-typedef]
             '(menu-item "Find Type Definition" eglot-find-typeDefinition :keys "C-c l D"
                         :enable (bound-and-true-p eglot--managed-mode)))
           (define-key eglot [sep-hier] '(menu-item "--" nil))
           (define-key eglot [jump-call-hier]
             '(menu-item "Show Call Hierarchy" eglot-show-call-hierarchy :keys "C-c l c"
                         :enable (bound-and-true-p eglot--managed-mode)))
           (define-key eglot [jump-type-hier]
             '(menu-item "Show Type Hierarchy" eglot-show-type-hierarchy :keys "C-c l t"
                         :enable (bound-and-true-p eglot--managed-mode)))
           (setcdr eglot (nreverse (cdr eglot)))
           eglot)))
  "Jump families injected as top-level submenus of the context menu.
Each element is (NAME . KEYMAP); a future family (flymake error
cycling, say) is one more cons here.")

(defun eeq/xref-context-menu (menu _click)
  "Add the jump family submenus to the plain right-click context menu."
  (define-key-after menu [separator-jump] '(menu-item "--" nil))
  (dolist (group eeq/xref-menu-groups)
    (define-key-after menu
        (vector (intern (concat "jump-" (car group))))
      (cons (car group) (cdr group))))
  menu)

(add-hook 'context-menu-functions #'eeq/xref-context-menu)

(provide 'config-xref)
;;; config.el ends here
