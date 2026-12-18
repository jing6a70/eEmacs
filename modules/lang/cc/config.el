;;; config.el --- C/C++: clangd via Eglot -*- lexical-binding: t; -*-
;; /modules/lang/cc/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (cc ...)).
;;   Depends on the lsp module.  Server registration here; custom functions
;;   in user-defined.el, hooks and key bindings in user-keybind.el,
;;   both loaded via estart.el.

;;; Code:

(eeq/load-module 'lsp)

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               (cons '(c-mode c-ts-mode c++-mode c++-ts-mode objc-mode)
                     (eglot-alternatives '(("clangd" "--background-index")
                                           "ccls")))))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-cc)
;;; config.el ends here
