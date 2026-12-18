;;; cc-treemacs.el --- C/C++: treemacs CProject submenu -*- lexical-binding: t; -*-
;; /modules/lang/cc/cc-treemacs.el
;;
;; The treemacs right-click menu extension: the menu builder, registration at
;; the bottom of this file, plus the silent .h/.c/.cpp pair creation it offers.

;;; Code:

;;; Declarations

(declare-function eeq/cc-insert-snippet "cc-yasnippet" (key))

;; Last arg t = FILEONLY: check-declare verifies the file, not a literal
;; defun.  These are cl-defstruct accessors / define-inline helpers.
(declare-function treemacs-project-at-point "treemacs-workspaces" () t)
(declare-function treemacs-project->path "treemacs-workspaces" (project) t)
(declare-function treemacs-node-at-point "treemacs-core-utils" ())
(declare-function treemacs-button-get "treemacs-core-utils" (button prop) t)
(declare-function treemacs--parent-dir "treemacs-core-utils" (path) t)
(defvar treemacs--mouse-project-list-functions) ; defined by treemacs

;;; Internal

(defun eeq/cc--c-project-p (root)
  "Non-nil when the directory ROOT looks like C/C++.
CMakeLists.txt alone counts (the usual case in this setup);
otherwise any C-family source/header directly in it does."
  (or (file-exists-p (expand-file-name "CMakeLists.txt" root))
      (directory-files root nil "\\.\\(c\\|cc\\|cpp\\|h\\|hpp\\)\\'")))

(defun eeq/cc--treemacs-project-root ()
  "Path of the project under point in the treemacs buffer, or nil.
Called from the right-click menu builder, where point already sits
on the clicked node."
  (when-let* ((project (treemacs-project-at-point)))
    (treemacs-project->path project)))

(defun eeq/cc--treemacs-click-dir ()
  "The directory targeted by the treemacs right-click.
The clicked node itself when it is a directory (subfolder or
project root); the clicked FILE's parent directory otherwise.
nil when point is not on a node."
  (when-let* ((node (treemacs-node-at-point)))
    (let ((path (treemacs-button-get node :path)))
      (if (file-directory-p path)
          path
        (treemacs--parent-dir path)))))

(defun eeq/cc--treemacs-cproject-menu ()
  "Build the CProject submenu items, at right-click time.
Offered when the clicked project is C/C++, when the clicked folder
itself is, or when the clicked folder is still empty (creating a
module there is how you bootstrap one).  Otherwise an inert note
-- the same fallback shape treemacs itself uses for its empty
project.el submenu."
  (if-let* ((dir (eeq/cc--treemacs-click-dir))
            (_ (or (when-let* ((root (eeq/cc--treemacs-project-root)))
                     (eeq/cc--c-project-p root))
                   (eeq/cc--c-project-p dir)
                   (directory-empty-p dir))))
      (list (vector "New C Module" #'eeq/cc-treemacs-new-module)
            (vector "New C++ Class" #'eeq/cc-treemacs-new-class))
    (list (vector "Not a C/C++ location" #'ignore))))

(defun eeq/cc--new-pair (dir name cpp?)
  "Create DIR/NAME.h and DIR/NAME.c (or .cpp when CPP?), silently.
The pair lands on disk with full skeletons but is NEVER displayed:
each fresh file is visited off-screen (find-file-noselect), filled
by auto-insert (guard / wired include), the class skeleton and the
ctor/dtor definitions expand on top in the C++ case, then the
buffer is saved and killed.  Opening is left to the user; treemacs'
file watch lists the pair immediately.  Existing files are never
touched."
  (let* ((header (expand-file-name (concat name ".h") dir))
         (source (expand-file-name
                  (concat name (if cpp? ".cpp" ".c")) dir)))
    (dolist (file (list header source))
      (unless (file-exists-p file)
        (make-directory (file-name-directory file) t)
        (write-region "" nil file nil 0)
        (with-current-buffer (find-file-noselect file)
          ;; auto-insert filled guard / incw on the off-screen visit
          (cond ((and cpp? (equal file header))
                 (goto-char (point-min))
                 (when (search-forward "#define" nil t)
                   (forward-line 2))
                 (eeq/cc-insert-snippet "class"))
                ((and cpp? (equal file source))
                 (goto-char (point-max))
                 (eeq/cc-insert-snippet "cppdefs")))
          (save-buffer)
          (kill-buffer))))
    source))

;;; Public

(defun eeq/cc-treemacs-new-module ()
  "From the treemacs right-click menu: create a C module pair.
Prompts for the base name (suggestion: Module); the pair lands in
the right-clicked folder (a file node means its parent), silently
-- guard and wired include included, opening left to the user."
  (interactive)
  (if-let* ((dir (eeq/cc--treemacs-click-dir)))
      (let ((name (read-string "Module name (file base): " "Module")))
        (message "Created: %s" (eeq/cc--new-pair dir name nil)))
    (user-error "Right-click on a folder or project node")))

(defun eeq/cc-treemacs-new-class ()
  "From the treemacs right-click menu: create a C++ class pair.
Prompts for the class name (suggestion: Object); NAME.h and NAME.cpp
land in the right-clicked folder, silently -- guard, class
skeleton, wired include and ctor/dtor definitions included."
  (interactive)
  (if-let* ((dir (eeq/cc--treemacs-click-dir)))
      (let ((name (read-string "Class name (file base): " "Object-Class")))
        (message "Created: %s" (eeq/cc--new-pair dir name t)))
    (user-error "Right-click on a folder or project node")))

;;; Hooks

;; treemacs right-click (GUI mouse-3): the Projects submenu gains a
;; CProject group offering "New C Module" / "New C++ Class".  treemacs
;; loads lazily, hence the after-load; the variable is its designed
;; extension point for this.
(with-eval-after-load 'treemacs-mouse-interface
  (add-to-list 'treemacs--mouse-project-list-functions
               '("CProject" . eeq/cc--treemacs-cproject-menu)))

;;; cc-treemacs.el ends here
