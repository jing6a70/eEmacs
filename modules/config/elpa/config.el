;;; config.el --- Package archives and activation -*- lexical-binding: t; -*-
;; /modules/config/elpa/config.el
;;
;; SYNOPSIS
;;   First entry of the config category in eeq/module-manifest; every
;;   other module's use-package :ensure t depends on it.
;;
;; DESCRIPTION
;;   Registers GNU ELPA, MELPA and NonGNU ELPA as archives.  Packages
;;   install into ~/.emacs.d/elpa/ on first use.  Emacs 29+ activates
;;   installed packages automatically on interactive startup, but NOT
;;   in noninteractive sessions -- batch smoke tests and scripts get
;;   an explicit package-activate-all here, otherwise every
;;   third-party package reports "Cannot load".

;;; Code:

(require 'package)
(add-to-list 'package-archives '("gnu" . "https://elpa.gnu.org/packages/") t)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(add-to-list 'package-archives '("nongnu" . "https://elpa.nongnu.org/nongnu/") t)

(when (version< emacs-version "29")
  (package-initialize))

(when noninteractive (package-activate-all))

(provide 'config-elpa)
;;; config.el ends here
