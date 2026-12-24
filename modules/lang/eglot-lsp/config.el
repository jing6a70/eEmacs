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

;; Prefix swap, not flatten: the old C-c L (act) map moved under C-c l
;; with its internal structure intact.  Audit notes: "f" hosts
;; xref-go-forward (the b/f back/forward pair), format-buffer moved
;; up to "F", region format lives at "w" -- a duplicated "r" would
;; silently win over xref-find-references in define-keymap.  "l" hosts
;; the corfu-mounted whole-line insert, so list-connections went to
;; "L".  "S" was dropped: consult-eglot-symbols is not installed; the
;; equivalent LSP workspace-symbol search is xref-find-apropos at
;; g a.
(defvar eglot-lsp-view-keymap
  (define-keymap
    ;; view
    "s" 'consult-imenu
    "c" 'consult-flymake
    "i" 'eglot-inlay-hints-mode
    ;; act on code (the refactor-* family: eglot 1.26 obsoleted its
    ;; eglot-code-action-* aliases in favor of Emacs 31's refactor
    ;; framework, which eglot plugs into via refactor-backend-functions)
    "n" 'refactor-rename
    "a" 'refactor
    "o" 'refactor-organize-imports
    "F" 'eglot-format-buffer
    "w" 'eglot-format
    ;; server / session state
    "h" 'eldoc-doc-buffer
    "e" 'eglot-events-buffer
    "E" 'eglot-stderr-buffer
    "L" 'eglot-list-connections
    "k" 'eglot-shutdown
    "R" 'eglot-reconnect
    ;; hierarchy analysis (clangd: typeHierarchy + callHierarchy)
    "H" (define-keymap
          "c" 'eglot-show-call-hierarchy
          "t" 'eglot-show-type-hierarchy)
    ;; the go-to family: everything that moves point lives here --
    ;; jump targets, the back/forward stack, other-window peek
    "g" (define-keymap
          "g" 'xref-find-definitions
          "G" 'xref-find-definitions-other-window
          "d" 'eglot-find-declaration
          "i" 'eglot-find-implementation
          "t" 'eglot-find-typeDefinition
          "r" 'xref-find-references
          "a" 'xref-find-apropos
          "b" 'xref-go-back
          "f" 'xref-go-forward
          "n" 'flymake-goto-next-error
          "p" 'flymake-goto-prev-error)))

(keymap-set global-map "C-c l" eglot-lsp-view-keymap)
(keymap-set global-map "M-9" 'flymake-show-project-diagnostics)

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-eglot-lsp)
;;; config.el ends here
