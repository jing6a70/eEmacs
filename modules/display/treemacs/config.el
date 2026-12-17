;;; config.el --- Treemacs: file tree project explorer -*- lexical-binding: t; -*-
;; /modules/display/treemacs/config.el
;;
;; SYNOPSIS
;;   Registered in eeq/module-manifest under (ui . (treemacs ...)), loaded at
;;   startup via (eeq/load-module 'treemacs), i.e. (require 'config-treemacs
;;   <this file>).  This file assembles options, bindings and three custom
;;   commands; every option is interpreted in the module READMEs.
;;
;; DESCRIPTION
;;   treemacs  A file tree side panel.  The project list has a single source
;;             of truth: project.el.  Treemacs's own persistence is disabled;
;;             on open, project.el's known projects are merged into the
;;             workspace; projects opened here are remembered in project.el
;;             too, so the dashboard section stays in sync.
;;
;; KEYS
;;   C-c t    eeq/treemacs-toggle                 toggle the side panel
;;   C-c T    eeq/treemacs-add-current-project    add project, then display
;;
;; SEE ALSO
;;   README.org -- English reference; README.zh.org -- the Chinese edition.

;;; Code:

(require 'project)

(defun eeq/treemacs-remember-current-project ()
  "Register the current buffer's project in project.el."
  (when-let* ((pr (project-current)))
    (project-remember-project pr)))

(defun eeq/treemacs-sync-project-el ()
  "Add project.el's known projects to the treemacs workspace."
  (dolist (root (project-known-project-roots))
    (let ((path (treemacs-canonical-path root)))
      (unless (treemacs-is-path path :in-workspace)
        (ignore-errors
          (treemacs-do-add-project-to-workspace
            path (treemacs--filename path)))))))

(defun eeq/treemacs-add-current-project ()
  "Add the current project to project.el and show it in treemacs."
  (interactive)
  (require 'treemacs)
  (eeq/treemacs-remember-current-project)
  (treemacs-add-and-display-current-project))

(defun eeq/treemacs-toggle (&optional arg)
  "Toggle treemacs; add the current project first if it is missing.
The root comes from project.el (the git repo root), not `default-directory'."
  (interactive "P")
  (require 'treemacs)
  (let ((root (when-let* ((pr (project-current)))
                (treemacs-canonical-path (project-root pr)))))
    (cond
     ((eq (treemacs-current-visibility) 'visible)
      (treemacs arg))
     ((and root (not (treemacs-is-path root :in-workspace)))
      (eeq/treemacs-remember-current-project)
      (treemacs-add-and-display-current-project))
     (t (treemacs arg)))))

(use-package treemacs
  :ensure t
  :init
  (setq treemacs-persist-file nil)
  :bind (("C-c t" . eeq/treemacs-toggle)
         ("C-c T" . eeq/treemacs-add-current-project))
  :config
  (setq treemacs-width 32)
  (treemacs-follow-mode t)
  (treemacs-filewatch-mode t)
  (treemacs-git-mode 'deferred)
  (add-hook 'treemacs-post-buffer-init-hook #'eeq/treemacs-sync-project-el))

(provide 'config-treemacs)
;;; config.el ends here
