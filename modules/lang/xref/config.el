;;; config.el --- xref: the jump menu -*- lexical-binding: t; -*-
;; /modules/lang/xref/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (... xref)).
;;
;; DESCRIPTION
;;   A menu-bar "跳转" menu mirroring the C-c l g sub-map (plus the
;;   two hierarchy commands), so every jump is reachable three
;;   ways, with the keymap untouched:
;;   * the C-c l g / C-c l H keymap (unchanged -- the menu ADDS,
;;     never replaces);
;;   * the menu bar (mouse), reachable also via F10 / S-F10 from
;;     the keyboard;
;;   * the C-mouse-3 "global menu" popup and the plain-right-click
;;     context menus (context-menu-mode, modules/config/msb).
;;   :keys annotations show the binding beside every item; the
;;   eglot-only finds and hierarchies are :enable-guarded on
;;   `eglot--managed-mode'.  Error cycling (C-c l g n/p) stays out
;;   on purpose: diagnostics, not symbol navigation.

;;; Code:

(declare-function eglot-find-declaration "eglot")
(declare-function eglot-find-implementation "eglot")
(declare-function eglot-find-typeDefinition "eglot")
(declare-function eglot-show-call-hierarchy "eglot")
(declare-function eglot-show-type-hierarchy "eglot")
(defvar eglot--managed-mode)
(defvar menu-bar-separator)

(let ((map (make-sparse-keymap "跳转")))
  ;; definitions
  (define-key map [jump-def]
    '(menu-item "跳转定义" xref-find-definitions :keys "C-c l g g"))
  (define-key map [jump-def-other]
    '(menu-item "另窗跳定义" xref-find-definitions-other-window
                :keys "C-c l g G"))
  (define-key map [sep-nav] menu-bar-separator)
  ;; the jump stack
  (define-key map [jump-back]
    '(menu-item "跳回" xref-go-back :keys "C-c l g b"))
  (define-key map [jump-fwd]
    '(menu-item "跳进" xref-go-forward :keys "C-c l g f"))
  (define-key map [sep-eglot] menu-bar-separator)
  ;; eglot-specific finds
  (define-key map [jump-decl]
    '(menu-item "声明" eglot-find-declaration :keys "C-c l g d"
                :enable (bound-and-true-p eglot--managed-mode)))
  (define-key map [jump-impl]
    '(menu-item "实现" eglot-find-implementation :keys "C-c l g i"
                :enable (bound-and-true-p eglot--managed-mode)))
  (define-key map [jump-typedef]
    '(menu-item "类型定义" eglot-find-typeDefinition :keys "C-c l g t"
                :enable (bound-and-true-p eglot--managed-mode)))
  (define-key map [sep-query] menu-bar-separator)
  ;; queries
  (define-key map [jump-refs]
    '(menu-item "查找引用" xref-find-references :keys "C-c l g r"))
  (define-key map [jump-apropos]
    '(menu-item "模糊找符号" xref-find-apropos :keys "C-c l g a"))
  (define-key map [sep-hier] menu-bar-separator)
  ;; hierarchies
  (define-key map [jump-call-hier]
    '(menu-item "调用链层级" eglot-show-call-hierarchy :keys "C-c l H c"
                :enable (bound-and-true-p eglot--managed-mode)))
  (define-key map [jump-type-hier]
    '(menu-item "类型层级" eglot-show-type-hierarchy :keys "C-c l H t"
                :enable (bound-and-true-p eglot--managed-mode)))
  ;; mount after the Tools menu
  (define-key-after global-map [menu-bar jump] (cons "跳转" map) 'tools))

(provide 'config-xref)
;;; config.el ends here
