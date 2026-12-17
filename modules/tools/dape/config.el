;;; config.el --- Dape: Debug Adapter Protocol for Emacs -*- lexical-binding: t; -*-
;; /modules/tools/dape/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (tools . (dape ...)), loaded at
;;   startup via (eeq/load-module 'dape), i.e. (require 'config-dape <this
;;   file>).  This file assembles options, one config entry, one custom
;;   command and the C-c d prefix map; every option is interpreted in the
;;   module READMEs.
;;
;; DESCRIPTION
;;   dape  A debug adapter client, the debugger counterpart of the language
;;         server protocol.  Ships gdb/gdb-remote configs for C/C++; the
;;         panel opens on the right, sessions start only when needed.
;;
;; KEYS
;;   C-c d    prefix; d local launch, a remote attach, the rest: c n s f u r
;;            P b e l p w i x q k R < > (see the README tables)
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(use-package dape
  :ensure t
  :config
  (when-let* ((cfg (assq 'gdb dape-configs)))
    (setcdr cfg (plist-put (cdr cfg) 'defer-launch-attach t)))
  (setq dape-buffer-window-arrangement 'right)
  (setq dape-configs (assq-delete-all 'gdb-remote dape-configs))
  (add-to-list 'dape-configs
               '(gdb-remote
                 modes (c-mode c-ts-mode c++-mode c++-ts-mode)
                 command (or (executable-find "gdb-multiarch") "gdb")
                 ensure dape-ensure-command
                 command-args ("--interpreter=dap")
                 :request "attach"))

  (defun eeq/dape-remote (program host port)
    "Attach PROGRAM on HOST:PORT through the gdb-remote dape config."
    (interactive
     (list (read-file-name "Local program: " default-directory nil t)
           (read-string "Target host: " "172.16.1.101")
           (read-string "Port: " "1234")))
    (let ((dape-command (cons 'gdb-remote
                               (list :program program
                                     :target (format "%s:%s" host port)))))
      (call-interactively #'dape)))

  (keymap-set global-map "C-c d"
    (with-no-warnings
      (let ((map (make-sparse-keymap)))
        (keymap-set map "d" #'dape)
        (keymap-set map "a" #'eeq/dape-remote)
        (keymap-set map "c" #'dape-continue)
        (keymap-set map "n" #'dape-next)
        (keymap-set map "s" #'dape-step-in)
        (keymap-set map "f" #'dape-step-out)
        (keymap-set map "u" #'dape-until)
        (keymap-set map "r" #'dape-restart)
        (keymap-set map "P" #'dape-pause)
        (keymap-set map "b" #'dape-breakpoint-toggle)
        (keymap-set map "e" #'dape-breakpoint-expression)
        (keymap-set map "l" #'dape-breakpoint-log)
        (keymap-set map "p" #'dape-evaluate-expression)
        (keymap-set map "w" #'dape-watch-dwim)
        (keymap-set map "i" #'dape-info)
        (keymap-set map "x" #'dape-memory)
        (keymap-set map "q" #'dape-quit)
        (keymap-set map "k" #'dape-kill)
        (keymap-set map "R" #'dape-repl)
        (keymap-set map "<" #'dape-stack-select-up)
        (keymap-set map ">" #'dape-stack-select-down)
        map))))

(provide 'config-dape)
;;; config.el ends here
