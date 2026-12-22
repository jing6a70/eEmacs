;;; config.el --- vterm: C-native terminal -*- lexical-binding: t; -*-
;; /modules/tools/vterm/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (tools . (vterm ...)), loaded
;;   at startup via (eeq/load-module 'vterm), i.e. (require 'config-vterm
;;   <this file>).  use-package defers vterm to first invocation; the C
;;   module was compiled at install time against the system libvterm.
;;
;; DESCRIPTION
;;   vterm  (MELPA: emacs-libvterm)  The terminal for this config: a C
;;     dynamic module around libvterm.  Each process-output callback
;;     reads everything the pty offers, parses it in C, and only the
;;     final screen state reaches the Emacs buffer -- one complete
;;     frame, one redisplay.  That is the property a 60fps full-screen
;;     TUI (opencode and friends) needs to render without flicker; the
;;     earlier pure-Elisp terminal (eat) displayed intermediate chunk
;;     states and has been removed.
;;     The C module is compiled once at install; after a future Emacs
;;     major-version bump, redo M-x vterm-module-compile (uses the
;;     system libvterm via USE_SYSTEM_LIBVTERM).
;;
;; KEYS
;;   C-x p t    eeq/vterm-project   vterm in the project root
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package vterm
  :ensure t
  :commands (vterm vterm-other-window)
  :config
  ;; Compile/recompile the C module against the system libvterm
  ;; (CachyOS: pacman -S libvterm) instead of the vendored copy.
  (setq vterm-module-cmake-args "-DUSE_SYSTEM_LIBVTERM=ON"))

(defun eeq/vterm-project ()
  "Open (or reuse) a vterm at the current project's root.
One terminal named after the project's directory, opened in the
project root, reused while it lives.  For a brand-new vterm in
the current directory, use M-x vterm."
  (interactive)
  (require 'project)
  (let* ((root (project-root (project-current t)))
         (name (format "*vterm %s*"
                       (file-name-nondirectory (directory-file-name root))))
         (buffer (get-buffer name)))
    (if (buffer-live-p buffer)
        (pop-to-buffer-same-window buffer)
      ;; The new vterm buffer inherits this; its shell starts there.
      (let ((default-directory root))
        (vterm name)))))

(with-eval-after-load 'project
  (keymap-set project-prefix-map "t" #'eeq/vterm-project))

(provide 'config-vterm)
;;; config.el ends here
