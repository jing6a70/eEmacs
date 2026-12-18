;;; config.el --- C/C++: clangd via Eglot -*- lexical-binding: t; -*-
;; /modules/lang/cc/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (cc ...)).
;;   Depends on the eglot-lsp module (see its LAYER CONTRACT).  Server
;;   registration here; custom functions in user-defined.el,
;;   hooks and key bindings in user-keybind.el, both loaded via
;;   estart.el.
;;
;; DESCRIPTION
;;   A pure language module: everything here is C-family.  Build-system
;;   glue (compile_commands.json, compile-command defaults) lives in
;;   modules/lang/cmake, which hooks C-family modes independently;
;;   future languages (go, rust) copy this module's shape without
;;   inheriting any of its specifics.

;;; Code:

(eeq/load-module 'eglot-lsp)

;; Fallback half of the header/source switcher (F4): tune the built-in
;; ff-get-other-file instead of reimplementing a search.  With these,
;; it covers same-directory pairs plus the classic src/include split;
;; clangd (the preferred half) handles every other layout.
(defvar cc-search-directories)          ; cc-vars.el, loaded with cc-mode
(defvar ff-always-try-to-create)        ; find-file.el, autoloaded
(setq cc-search-directories '("." "../include" "../src"))
;; ...and when no counterpart exists, ff would quietly create an empty
;; buffer; eeq/eglot-switch-header wants an error message instead.
(setq ff-always-try-to-create nil)

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               (cons '(c-mode c-ts-mode c++-mode c++-ts-mode objc-mode)
                     (eglot-alternatives '(("clangd" "--background-index")
                                           "ccls")))))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-cc)
;;; config.el ends here
