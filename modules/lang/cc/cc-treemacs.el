;;; cc-treemacs.el --- CProject assembly: instances, commands, menu, hook -*- lexical-binding: t; -*-
;; /modules/lang/cc/cc-treemacs.el
;;
;; THE ASSEMBLY FILE of the treemacs CProject extension -- the only
;; file of this feature with load-time side effects.  Everything it
;; assembles is defined elsewhere, in the pure class library
;; treemacs/:
;;
;;   treemacs/cc-treemacs-com.el    base class: pair/click domain,
;;                                 eeq/cc--lang + the create flow + engine
;;   treemacs/cc-treemacs-clang.el  C subclass (type only)
;;   treemacs/cc-treemacs-cpp.el    C++ subclass (type + skeleton overrides)
;;
;; What loading THIS file does, in order: instantiate the two
;; language singletons and register them, define the public
;; commands, define the menu builder, and mount the deferred
;; treemacs hook at the bottom.  Answering "where do the objects
;; live / where does the hook mount" = this file, top to bottom.

;;; Code:

(require 'cl-lib)                             ; part of the base idiom

;; The class library first (elisp's #include: each class file
;; provides its feature; loading through estart.el makes these
;; requires no-ops, in isolation they load the files directly).
(require 'cc-treemacs-com
         (expand-file-name "treemacs/cc-treemacs-com.el"
                           (file-name-directory
                            (or load-file-name buffer-file-name
                                default-directory))))
(require 'cc-treemacs-clang
         (expand-file-name "treemacs/cc-treemacs-clang.el"
                           (file-name-directory
                            (or load-file-name buffer-file-name
                                default-directory))))
(require 'cc-treemacs-cpp
         (expand-file-name "treemacs/cc-treemacs-cpp.el"
                           (file-name-directory
                            (or load-file-name buffer-file-name
                                default-directory))))

(declare-function treemacs-refresh "treemacs-interface" () t)
(defvar treemacs--mouse-project-list-functions) ; defined by treemacs

;;; The languages: instantiation and registration

;; The base-pointer table: entries are eeq/cc--lang (base) references
;; pointing at the subclass singletons below; the menu and the
;; commands speak to the interface only, dispatch happens per entry.
(defvar eeq/cc--treemacs-langs nil
  "Registered eeq/cc--lang (base) objects, in menu order.
Each entry points at a subclass instance (clang/cpp); dispatch
goes through the pure-virtual interface.")

(defconst eeq/cc--lang-c
  (make-eeq/cc--clang
   :name "C"
   :menu-label "New C Module"
   :source-ext "c"
   :default-name "Module"
   :command #'eeq/cc-treemacs-new-module
   :delete-command #'eeq/cc-treemacs-delete-c-module)
  "The one C language object, in the CProject menu.")

(add-to-list 'eeq/cc--treemacs-langs eeq/cc--lang-c 'append)

(defconst eeq/cc--lang-cpp
  (make-eeq/cc--cpp
   :name "C++"
   :menu-label "New C++ Class"
   :source-ext "cpp"
   :default-name "Object-Class"
   :command #'eeq/cc-treemacs-new-class
   :delete-command #'eeq/cc-treemacs-delete-cpp-class)
  "The one C++ language object, in the CProject menu.")

(add-to-list 'eeq/cc--treemacs-langs eeq/cc--lang-cpp 'append)

;;; Internal

(defun eeq/cc--treemacs-cproject-menu ()
  "Build the CProject submenu items, at right-click time.
The registered languages' New actions appear when the clicked
project is C/C++, when the clicked folder itself is, or when the
clicked folder is still empty.  One Delete item joins them per
language that has a claim on disk under the click (both can
appear when a header pairs with .c AND .cpp sources).  Otherwise
an inert note -- the same fallback shape treemacs itself uses for
its empty project.el submenu."
  (if-let* ((click (eeq/cc--click-at-point))
            (_ (eeq/cc--click-c-location-p click)))
      (append
       (mapcar #'eeq/cc--lang-menu-item eeq/cc--treemacs-langs)
       (delete nil
               (mapcar (lambda (lang)
                         (when-let* ((pair (eeq/cc--lang-click-pair lang click)))
                           (eeq/cc--lang-delete-item lang pair)))
                       eeq/cc--treemacs-langs)))
    (list (vector "Not a C/C++ location" #'ignore))))

;;; Public

(defun eeq/cc-treemacs-new-module ()
  "From the treemacs right-click menu: create a C module pair.
Prompts for the base name (suggestion: Module); the pair lands in
the right-clicked folder (a file node means its parent), silently
-- guard and wired include included, opening left to the user."
  (interactive)
  (if-let* ((click (eeq/cc--click-at-point)))
      (eeq/cc--lang-pair-create eeq/cc--lang-c click)
    (user-error "Right-click on a folder or project node")))

(defun eeq/cc-treemacs-new-class ()
  "From the treemacs right-click menu: create a C++ class pair.
Prompts for the class name (suggestion: Object); NAME.h and NAME.cpp
land in the right-clicked folder, silently -- guard, class
skeleton, wired include and ctor/dtor definitions included."
  (interactive)
  (if-let* ((click (eeq/cc--click-at-point)))
      (eeq/cc--lang-pair-create eeq/cc--lang-cpp click)
    (user-error "Right-click on a folder or project node")))

(defun eeq/cc-treemacs-delete-c-module ()
  "From the treemacs right-click menu: delete a C module pair.
Either half works (NAME.h or NAME.c); the confirmation names
every file.  All-or-nothing: unsaved changes abort before
anything is asked, clean buffers are killed first, files go to
the system trash (like treemacs' own delete), and the view
refresh is explicit on top of the file watch."
  (interactive)
  (if-let* ((click (eeq/cc--click-at-point)))
      (when (eeq/cc--lang-delete eeq/cc--lang-c click)
        (treemacs-refresh))
    (user-error "Right-click on a folder or project node")))

(defun eeq/cc-treemacs-delete-cpp-class ()
  "From the treemacs right-click menu: delete a C++ class pair.
Either half works (NAME.h or NAME.cpp/.cc/.cxx); the confirmation
names every file.  All-or-nothing: unsaved changes abort before
anything is asked, clean buffers are killed first, files go to
the system trash (like treemacs' own delete), and the view
refresh is explicit on top of the file watch."
  (interactive)
  (if-let* ((click (eeq/cc--click-at-point)))
      (when (eeq/cc--lang-delete eeq/cc--lang-cpp click)
        (treemacs-refresh))
    (user-error "Right-click on a folder or project node")))

;;; Hooks

;; treemacs right-click (GUI mouse-3): the Projects submenu gains a
;; CProject group: one New action per registered language plus one
;; contextual Delete per language with a claim under the click.
;; treemacs loads lazily, hence the after-load; the variable is its
;; designed extension point for this.  The hook body runs when treemacs'
;; mouse interface loads -- the one deferred side effect of this
;; file; everything above evaluated at load time already.
(with-eval-after-load 'treemacs-mouse-interface
  (add-to-list 'treemacs--mouse-project-list-functions
               '("CProject" . eeq/cc--treemacs-cproject-menu)))

;;; cc-treemacs.el ends here
