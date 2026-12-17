;;; config.el --- Cross-version patches for newer packages -*- lexical-binding: t; -*-
;; /modules/config/compat/config.el
;;
;; SYNOPSIS
;;   Sixth entry of the config category in eeq/module-manifest.
;;
;; DESCRIPTION
;;   Patches for the case where a third-party package is newer than the
;;   built-in library it touches; every entry carries its origin and its
;;   expiry condition.
;;
;;   project 0.12.0 (GNU ELPA, eglot 1.26's dependency) reads
;;   Buffer-menu-show-internal on Emacs 29 -- a variable defined by
;;   buff-menu.el only in Emacs 30.  Without the patch, C-x p b
;;   (project-list-buffers) signals void-variable.  Emacs 30+ has its
;;   own (nil) definition, so the patch guards itself away.
;;
;; NOTES
;;   The feature is config-compat, never compat: the ELPA package of
;;   that name is required by corfu/cape/vertico/consult/orderless;
;;   providing 'compat would short-circuit their (require 'compat)
;;   and break those packages.

;;; Code:

(when (version< emacs-version "30")
  (defvar Buffer-menu-show-internal nil
    "Compat declaration for project.el on Emacs < 30."))

(provide 'config-compat)
;;; config.el ends here
