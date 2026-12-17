;;; config.el --- Byte/native compile warning tuning -*- lexical-binding: t; -*-
;; /modules/config/suppress/config.el
;;
;; SYNOPSIS
;;   Fifth entry of the config category in eeq/module-manifest.
;;
;; DESCRIPTION
;;   Three suppressions, each version-guarded and independently
;;   removable:
;;   1. docstring-width warnings above 120 columns (default 80);
;;   2. the not-unused warning (underscore-prefixed variables,
;;      e.g. llama.el) and the lexical warning (macro-expansion false
;;      positives, e.g. diff-hl-flydiff.el) -- both are common noise
;;      from MELPA packages;
;;   3. JIT native compilation of GNU ELPA project 0.12.0 (eglot 1.26's
;;      dependency) on Emacs < 30: it references two Emacs 30 variables,
;;      so background compilation emits two "Warning (comp)" lines.  The
;;      package ships a .elc, so skipping native compilation only
;;      degrades to bytecode; the missing runtime variable is defined by
;;      modules/config/compat/config.el.  Drop this block once on
;;      Emacs 30+.
;;
;; NOTES
;;   On Emacs 31 entry 3 is inert (version guard); it stays as the
;;   recipe for the supported Emacs 29 minimum.

;;; Code:

(defvar native-comp-jit-compilation-deny-list)

(when (version<= "28.1" emacs-version)
  (setq byte-compile-docstring-max-column 120)
  (setq byte-compile-warnings '(not not-unused lexical)))

(when (and (version< emacs-version "30")
           (fboundp 'native-comp-available-p)
           (native-comp-available-p))
  (with-eval-after-load 'comp
    (add-to-list 'native-comp-jit-compilation-deny-list "/project\\.el\\'")))

(provide 'config-suppress)
;;; config.el ends here
