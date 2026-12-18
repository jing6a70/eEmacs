;;; user-defined.el --- treemacs custom functions -*- lexical-binding: t; -*-
;; /modules/display/treemacs/user-defined.el
;; Loaded by estart.el.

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

;;; user-defined.el ends here
