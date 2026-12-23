;;; config.el --- C/C++: clangd via Eglot -*- lexical-binding: t; -*-
;; /modules/lang/cc/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (cc ...)).
;;   Depends on the eglot-lsp module (see its LAYER CONTRACT).  Server
;;   registration here; custom functions live in cc-eglot.el /
;;   cc-yasnippet.el / cc-auto-insert.el / cc-treemacs.el; mode hooks sit at
;;   the bottom of those files, key bindings in ekeybind.el, all loaded via
;;   estart.el.
;;
;; DESCRIPTION
;;   A pure language module: everything here is C-family.  Build-system
;;   glue (compile_commands.json, compile-command defaults) lives in
;;   modules/lang/cmake, which hooks C-family modes independently;
;;   future languages (go, rust) copy this module's shape without
;;   inheriting any of its specifics.

;;; Code:

;; Same-module functions defined by cc-auto-insert.el; estart.el loads
;; it after this file, declares keep the byte-compiler quiet.
(declare-function eeq/cc-insert-guard "cc-auto-insert")
(declare-function eeq/cc-insert-wired-include "cc-auto-insert")

(eeq/load-module 'eglot-lsp)

;; Fallback half of the header/source switcher (F4): tune the built-in
;; ff-get-other-file instead of reimplementing a search.  With these,
;; it covers same-directory pairs plus the classic src/include split;
;; clangd (the preferred half) handles every other layout.
(defvar cc-search-directories)          ; cc-vars.el, loaded with cc-mode
(defvar ff-always-try-to-create)        ; find-file.el, autoloaded
(setq cc-search-directories '("." "../include" "../src"))
;; ...and when no counterpart exists, F4 CREATES it: the new empty
;; buffer triggers auto-insert (below), which injects the guard /
;; include template.  One key press gives the file pair its wiring.
(setq ff-always-try-to-create t)

;; New-file skeletons, with ALL template content in plain snippet
;; files (snippets/c-mode/: cstd_preprocessor_guard_c90 / incw / class / cppdefs) -- never
;; embedded in lisp strings.  auto-insert (built-in) just picks which
;; template a freshly created .h / .c / .cpp opens with; the generic
;; dispatcher lives in cc-yasnippet.el (eeq/cc-insert-snippet).
(defvar auto-insert-query)              ; autoinsert.el defcustom
(defvar auto-insert)                    ; autoinsert.el defcustom
(setq auto-insert-query nil)           ; no y-or-n on every new file
;; t (not the default `not-modified'): files created by treemacs `cf'
;; or by F4 already exist on disk; marking the buffer modified after
;; injection keeps standard unsaved-changes semantics instead of a
;; silent-loss window on quit.
(setq auto-insert t)
(auto-insert-mode 1)
(define-auto-insert "\\.h\\'" #'eeq/cc-insert-guard)
(define-auto-insert "\\.c\\'" #'eeq/cc-insert-wired-include)
(define-auto-insert "\\.cpp\\'" #'eeq/cc-insert-wired-include)

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode objc-mode)
                 . ("clangd" "--background-index"))))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-cc)
;;; config.el ends here
