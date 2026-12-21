;;; cc-treemacs-com.el --- CProject base class: domain + language base -*- lexical-binding: t; -*-
;; /modules/lang/cc/treemacs/cc-treemacs-com.el
;;
;; BASE CLASS of the treemacs CProject menu extension -- pure
;; definitions, zero load-time side effects (only the provide at the
;; very bottom).  Owns what the C family shares: the domain value
;; objects (a CLICK is where the right-click happened, a PAIR is the
;; header/source unit a module or class is created as -- and deleted
;; as), the language base class (eeq/cc--lang) with the whole create
;; flow, and the creation engine.  The per-language subclasses live
;; next door (clang: C, cpp: C++); ALL the assembly -- singleton
;; instantiation, registration, public commands, the menu builder and
;; the treemacs hook -- lives in ../cc-treemacs.el, the only file of
;; this feature with load-time side effects.
;;
;; OBJECT MODEL
;;   Value objects as cl-defstruct records with cl-defmethod
;;   generics, the same idiom treemacs models its own domain in (the
;;   treemacs-project accessors declared below are exactly that).
;;   Objects are captured fresh at every use, menu time and action
;;   time again, because point stays on the clicked node while the
;;   menu is up but the disk may change in between.  Deliberately
;;   NOT objects: the directory predicate (eeq/cc--c-project-p) and
;;   the creation engine (eeq/cc--new-pair) stay plain functions.
;;
;; THE LANGUAGE INTERFACE
;;   The per-language behavior is a pure-virtual interface: three
;;   generics declared here (lang-source-exts / lang-click-pair /
;;   lang-delete), each implemented by the subclasses -- clang.el
;;   matches and deletes the .h/.c family, cpp.el the .h + C++
;;   sources family.  Calling one on a bare base instance is an
;;   error, exactly like instantiating an abstract class.
;;   Everything shared stays here as concrete base members: the
;;   pair/click data model, the five-step delete contract, the
;;   creation engine.  ../cc-treemacs.el creates the subclass
;;   instances and points base references at them
;;   (eeq/cc--treemacs-langs), so the menu and the commands speak
;;   to the interface only.

;;; Code:

(require 'cl-lib)                             ; cl-defstruct / cl-defmethod

;;; Declarations

;; Last arg t = FILEONLY: check-declare verifies the file, not a literal
;; defun.  These are cl-defstruct accessors / define-inline helpers.
(declare-function treemacs-project-at-point "treemacs-workspaces" () t)
(declare-function treemacs-project->path "treemacs-workspaces" (project) t)
(declare-function treemacs-node-at-point "treemacs-core-utils" ())
(declare-function treemacs-button-get "treemacs-core-utils" (button prop) t)
(declare-function treemacs--parent-dir "treemacs-core-utils" (path) t)

;;; The object model

;; --- The pair: the unit a module or class lives and dies as.

(cl-defstruct eeq/cc--pair
  "A C-family header/source pair on disk.
FILES holds the header(s) first, then the source(s).  Never
empty, never in another order."
  files)

(defconst eeq/cc--pair-header-exts '("h" "hpp")
  "The header extensions of a pair.
Headers are language-independent; the source side belongs to the
languages (see `eeq/cc--lang-source-exts' in each subclass).")

(defun eeq/cc--pair-existing (base exts)
  "Every existing file BASE.EXT for EXT in EXTS, in EXTS' order."
  (delete nil
          (mapcar (lambda (ext)
                    (let ((f (concat base "." ext)))
                      (and (file-exists-p f) f)))
                  exts)))

(cl-defmethod eeq/cc--pair-label ((pair eeq/cc--pair))
  "PAIR as it appears in menus, confirms and reports: \"Foo.h + Foo.c\"."
  (mapconcat #'file-name-nondirectory (eeq/cc--pair-files pair) " + "))

(cl-defmethod eeq/cc--pair-check-clean ((pair eeq/cc--pair))
  "Signal when a file of PAIR has unsaved changes.
The delete contract is all-or-nothing: this fires BEFORE anything
is asked or touched, so a confirmation can never offer a
destructive no-op."
  (dolist (file (eeq/cc--pair-files pair))
    (when-let* ((buffer (find-buffer-visiting file)))
      (when (buffer-modified-p buffer)
        (user-error "%s has unsaved changes: save or discard first"
                    (file-name-nondirectory file))))))

(cl-defmethod eeq/cc--pair-kill-buffers ((pair eeq/cc--pair))
  "Kill the buffers visiting PAIR's files.
Only meaningful on a pair that passed `eeq/cc--pair-check-clean'."
  (dolist (file (eeq/cc--pair-files pair))
    (when-let* ((buffer (find-buffer-visiting file)))
      (kill-buffer buffer))))

(cl-defmethod eeq/cc--pair-trash ((pair eeq/cc--pair))
  "Send PAIR's files to the system trash, reporting failures.
A file gone between menu and click is a report, not an abort: the
rest of the pair still goes."
  (dolist (file (eeq/cc--pair-files pair))
    (condition-case err
        (delete-file file delete-by-moving-to-trash)
      (error (message "Deleting %s failed: %s"
                      (file-name-nondirectory file)
                      (error-message-string err))))))

(defun eeq/cc--pair-delete-flow (pair)
  "The shared all-or-nothing delete contract on PAIR.
check-clean aborts before anything is asked; a decline yields
nil; a success trashes the files and yields t.  The view refresh
belongs to the caller (the public command in ../cc-treemacs.el)."
  (eeq/cc--pair-check-clean pair)          ; all-or-nothing: aborts first
  (when (yes-or-no-p (format "Delete %s? " (eeq/cc--pair-label pair)))
    (eeq/cc--pair-kill-buffers pair)
    (eeq/cc--pair-trash pair)
    (message "Deleted: %s" (eeq/cc--pair-label pair))
    t))

;; --- The click: where the right-click happened.

(cl-defstruct eeq/cc--click
  "Where one treemacs right-click happened.
PATH is the clicked node (a directory or a file), DIR what an
action targets there (the node itself, or a file's parent), ROOT
the treemacs project under it, nil outside one."
  path dir root)

(defun eeq/cc--click-at-point ()
  "Capture the right-click at point, or nil off-node.
Point sits on the clicked node while the menu is up, so this
works at menu time and, called again, at action time."
  (when-let* ((node (treemacs-node-at-point))
              (path (treemacs-button-get node :path)))
    (make-eeq/cc--click
     :path path
     :dir (if (file-directory-p path)
              path
            (treemacs--parent-dir path))
     :root (when-let* ((project (treemacs-project-at-point)))
             (treemacs-project->path project)))))

(cl-defmethod eeq/cc--click-c-location-p ((click eeq/cc--click))
  "Non-nil when CProject opens at CLICK.
The project is C/C++, or the clicked folder itself is, or the
clicked folder is still empty -- creating a module there is how
you bootstrap one."
  (or (when-let* ((root (eeq/cc--click-root click)))
        (eeq/cc--c-project-p root))
      (eeq/cc--c-project-p (eeq/cc--click-dir click))
      (directory-empty-p (eeq/cc--click-dir click))))

;; --- The language base class: what the per-language subclasses inherit.

(cl-defstruct eeq/cc--lang
  "Base class of one C-family language offered by CProject.
Subclasses (clang: C, cpp: C++) :include this, fill the slots
with their data and override the skeleton hooks where their
content differs; the whole create flow below is the base's."
  name              ; "C" / "C++" -- prompts and reports
  menu-label        ; "New C Module" / "New C++ Class" -- the menu entry
  source-ext        ; "c" / "cpp" -- the created pair's source half
  default-name      ; "Module" / "Object-Class" -- read-string suggestion
  command           ; the public create entry the menu item runs
  delete-command)   ; the public delete entry the delete item runs

(cl-defmethod eeq/cc--lang-menu-item ((lang eeq/cc--lang))
  "LANG's right-click menu entry."
  (vector (eeq/cc--lang-menu-label lang) (eeq/cc--lang-command lang)))

(cl-defmethod eeq/cc--lang-pair-create ((lang eeq/cc--lang) click)
  "LANG's create action at CLICK: prompt, create, report.
The flow is entirely the base's; a subclass varies it only
through slots and the two skeleton hooks."
  (let ((name (read-string (format "%s name (file base): "
                                   (eeq/cc--lang-name lang))
                           (eeq/cc--lang-default-name lang))))
    (message "Created: %s"
             (eeq/cc--new-pair (eeq/cc--click-dir click) name
                               (eeq/cc--lang-source-ext lang) lang))))

(cl-defmethod eeq/cc--lang-skeleton-header ((_lang eeq/cc--lang) _file)
  "Extra header skeleton beyond what auto-insert filled.
Base: none -- a plain language needs nothing past the guard.
Called with the fresh header's buffer current."
  nil)

(cl-defmethod eeq/cc--lang-skeleton-source ((_lang eeq/cc--lang) _file)
  "Extra source skeleton beyond what auto-insert filled.
Base: none.  Called with the fresh source's buffer current."
  nil)

;; --- The language interface: pure virtuals, no base bodies.

;; elisp's virtual function table: com declares, each subclass
;; (clang.el / cpp.el) implements its own.
(cl-defgeneric eeq/cc--lang-source-exts (lang)
  "The source extensions LANG's units consist of.")

(cl-defgeneric eeq/cc--lang-click-pair (lang click)
  "Resolve LANG's pair at CLICK: the language's own matching.
clang.el matches the .h/.c family, cpp.el the .h + C++ sources
family.  Returns the pair, header first, or nil when the click
is not on one half of LANG's unit on disk.")

(cl-defgeneric eeq/cc--lang-delete (lang click)
  "Delete LANG's unit at CLICK.
Each implementation resolves via `eeq/cc--lang-click-pair'
(nil = user-error, the click is not on this language's half),
then runs the shared all-or-nothing contract
`eeq/cc--pair-delete-flow' (nil = declined, t = deleted).")

(defconst eeq/cc--lang-new-prefix "New "
  "The prefix every language's create menu-label starts with.
The delete entry reuses the label with this prefix swapped.")

(cl-defmethod eeq/cc--lang-delete-item ((lang eeq/cc--lang) pair)
  "LANG's right-click delete entry for PAIR.
The label names every file about to go."
  (vector (format "Delete %s: %s"
                  (substring (eeq/cc--lang-menu-label lang)
                             (length eeq/cc--lang-new-prefix))
                  (eeq/cc--pair-label pair))
          (eeq/cc--lang-delete-command lang)))

;;; Internal

(defun eeq/cc--c-project-p (root)
  "Non-nil when the directory ROOT looks like C/C++.
CMakeLists.txt alone counts (the usual case in this setup);
otherwise any C-family source/header directly in it does."
  (or (file-exists-p (expand-file-name "CMakeLists.txt" root))
      (directory-files root nil "\\.\\(c\\|cc\\|cpp\\|h\\|hpp\\)\\'")))

(defun eeq/cc--new-pair (dir name source-ext lang)
  "Create DIR/NAME.h and DIR/NAME.SOURCE-EXT for LANG, silently.
The pair lands on disk with full skeletons but is NEVER displayed:
each fresh file is visited off-screen (find-file-noselect), filled
by auto-insert (guard / wired include), LANG's skeleton hooks add
the language's own content on top, then the buffer is saved and
killed.  Opening is left to the user; treemacs' file watch lists
the pair immediately.  Existing files are never touched."
  (let* ((header (expand-file-name (concat name ".h") dir))
         (source (expand-file-name (concat name "." source-ext) dir)))
    (dolist (file (list header source))
      (unless (file-exists-p file)
        (make-directory (file-name-directory file) t)
        (write-region "" nil file nil 0)
        (with-current-buffer (find-file-noselect file)
          ;; auto-insert filled guard / incw on the off-screen visit
          (if (equal file header)
              (eeq/cc--lang-skeleton-header lang file)
            (eeq/cc--lang-skeleton-source lang file))
          (save-buffer)
          (kill-buffer))))
    source))

(provide 'cc-treemacs-com)
;;; cc-treemacs-com.el ends here
