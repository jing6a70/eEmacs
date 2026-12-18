;;; treemacs-project.el --- treemacs: project.el sync helpers -*- lexical-binding: t; -*-
;; /modules/display/treemacs/treemacs-project.el
;; Loaded by estart.el.
;;
;; treemacs is loaded lazily, so this file only declares the treemacs
;; functions it calls.  treemacs-is-path is a macro; the functions that use
;; it either require treemacs first or run from a treemacs hook, by which
;; time the macro is available.

;;; Code:

;;; Declarations

(require 'project)

(declare-function treemacs-canonical-path "treemacs-core-utils" (path) t)
(declare-function treemacs--filename "treemacs-core-utils" (file) t)
(declare-function treemacs-do-add-project-to-workspace "treemacs-workspaces"
                  (path name))
(declare-function treemacs-add-and-display-current-project "treemacs" ())
(declare-function treemacs-current-visibility "treemacs-scope" () t)
(declare-function treemacs "treemacs" (&optional arg))
(defvar treemacs-post-buffer-init-hook)

;;; Public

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

;;; Hooks

(add-hook 'treemacs-post-buffer-init-hook #'eeq/treemacs-sync-project-el)

;;; treemacs-project.el ends here
