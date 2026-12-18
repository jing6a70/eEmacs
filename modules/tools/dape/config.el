;;; config.el --- dape: Debug Adapter Protocol for Emacs -*- lexical-binding: t; -*-
;; /modules/tools/dape/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (tools . (dape ...)).
;;   use-package, dape-configs and the C-c d plugin-command keymap here;
;;   custom function in dape-remote.el, its key in ekeybind.el, both loaded
;;   via estart.el.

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
                 :request "attach")))

;; C-c d prefix map: plugin commands only; the custom "a" key lives in
;; ekeybind.el and is added after this map exists.
(keymap-set global-map "C-c d"
  (with-no-warnings
    (let ((map (make-sparse-keymap)))
      (keymap-set map "d" #'dape)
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
      map)))

(load (expand-file-name "estart.el"
                        (file-name-directory load-file-name)))

(provide 'config-dape)
;;; config.el ends here
