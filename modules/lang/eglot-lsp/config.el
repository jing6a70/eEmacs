;;; config.el --- eglot-lsp: the LSP layer, built on eglot -*- lexical-binding: t; -*-
;; /modules/lang/eglot-lsp/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (lang . (eglot-lsp ...)).
;;   use-package and keymaps here; the shared start function lives in
;;   eglot-lsp-start.el, custom-function key bindings in ekeybind.el,
;;   both loaded via estart.el.
;;
;; LAYER CONTRACT
;;   This is the language-agnostic LSP base layer.  A language module
;;   (cc today; go, rust, ... later) is a sibling modules/lang/<lang>/ and:
;;   1. calls (eeq/load-module 'eglot-lsp) first in its config.el, then
;;      registers its server in `eglot-server-programs' there;
;;   2. defines the start function in <lang>-eglot.el (prefix eeq/<lang>-;
;;      cc: cc-eglot.el), which calls
;;      `eeq/eglot-lsp-ensure-with-server' (warns once when the server is
;;      missing, never blocks other languages);
;;   3. hooks that start function into its modes at the bottom of that
;;      file (cc: bottom of cc-eglot.el) and puts its custom-function
;;      key bindings in ekeybind.el;
;;   4. optionally mounts language-specific keys into the shared
;;      `eglot-lsp-view-keymap' (C-c l: the single LSP prefix), and
;;      claims its own C-c <letter> prefix if it
;;      needs more (cc: none yet, lang/cmake: C-c m).
;;   Full recipe with code: README.org, section "Adding a language".

;;; Code:

(setq read-process-output-max (* 1024 1024))

(use-package which-key
  :ensure t
  :init (which-key-mode 1))

(unless (package-installed-p 'eglot '(1 26))
  (condition-case err
      (progn
        (package-refresh-contents)
        (let ((desc (cadr (assq 'eglot package-archive-contents))))
          (when desc (package-install desc)))
        (display-warning
         'eglot
         "Installed eglot 1.26 from GNU ELPA; restart Emacs to activate (built-in 1.15 is incompatible with jsonrpc 1.0.30)"))
    (error (display-warning
            'eglot (format "eglot 1.26 from GNU ELPA install failed: %S" err)))))

(use-package eglot
  :ensure nil
  :commands (eglot eglot-ensure)
  :init
  (setq eglot-autoshutdown t
        ;; 0.5 -> 0.3: sync edits a little sooner.  clangd and friends are
        ;; cheap to poke; diagnostics land noticeably earlier while typing.
        eglot-send-changes-idle-time 0.3
        eglot-extend-to-xref t))

;; Flattened C-c l: the old "g" and "H" sub-maps dissolved into single
;; letters -- d declaration / D type definition / i implementation,
;; n/p flymake error cycling, c/t hierarchies.  consult-flymake moved
;; c -> f to free "c" for call hierarchy; inlay hints moved i -> I to
;; free "i" for find-implementation.  Two sub-maps regroup the rest:
;; R = act on code (refactor family + format), S = session/server
;; state (shutdown/reconnect are system-level pairs, hence S d / S r,
;; not top-level single keys).  Audit notes carried over: "l" still
;; hosts the corfu-mounted whole-line insert, "." the cc-mounted
;; header/source switch.  The xref half of the old g map lives in
;; xref-view-keymap (C-c x); its n/p = go-back/go-forward, so the
;; n/p meaning differs between the two prefixes on purpose.
(defvar eglot-lsp-view-keymap
  (define-keymap
    ;; view
    "s" 'consult-imenu
    "f" 'consult-flymake
    "I" 'eglot-inlay-hints-mode
    ;; the LSP go-to family: server-side finds + flymake error
    ;; cycling; the xref half lives in xref-view-keymap (C-c x)
    "d" 'eglot-find-declaration
    "D" 'eglot-find-typeDefinition
    "i" 'eglot-find-implementation
    "n" 'flymake-goto-next-error
    "p" 'flymake-goto-prev-error
    ;; hierarchy analysis (clangd: typeHierarchy + callHierarchy)
    "c" 'eglot-show-call-hierarchy
    "t" 'eglot-show-type-hierarchy
    ;; act on code (the refactor-* family: eglot 1.26 obsoleted its
    ;; eglot-code-action-* aliases in favor of Emacs 31's refactor
    ;; framework, which eglot plugs into via refactor-backend-functions)
    "R" (define-keymap
          "f" 'refactor
          "r" 'refactor-rename
          "o" 'refactor-organize-imports
          "F" 'eglot-format-buffer
          "w" 'eglot-format)
    ;; server / session state
    "S" (define-keymap
          "h" 'eldoc-doc-buffer
          "e" 'eglot-events-buffer
          "s" 'eglot-stderr-buffer
          "l" 'eglot-list-connections
          "d" 'eglot-shutdown
          "r" 'eglot-reconnect)))

(defvar xref-view-keymap
  (define-keymap
    "d" 'xref-find-definitions
    "D" 'xref-find-definitions-other-window
    "f" 'xref-find-references
    "F" 'xref-find-apropos
    "n" 'xref-go-back
    "p" 'xref-go-forward))

(keymap-set global-map "C-c l" eglot-lsp-view-keymap)
(keymap-set global-map "C-c x" xref-view-keymap)
(keymap-set global-map "M-9" 'flymake-show-project-diagnostics)

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-eglot-lsp)
;;; config.el ends here
