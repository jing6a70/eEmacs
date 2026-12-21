;;; cc-treemacs-test.el --- batch tests for the CProject treemacs/ chain -*- lexical-binding: t; -*-
;; /tests/cc-treemacs-test.el
;; Run from the repository root:  emacs -Q --batch -l tests/cc-treemacs-test.el
;;; Code:

(defvar tp--pass 0)
(defvar tp--fail 0)
(defun tp--ok (label ok)
  (if ok (cl-incf tp--pass) (cl-incf tp--fail))
  (unless ok (message "FAIL: %s" label)))

(require 'cl-lib)

;; The repository root = the parent of this file's directory.
(defconst tp--this-dir (file-name-directory
                        (or load-file-name buffer-file-name default-directory)))
(defconst tp--repo (expand-file-name ".." tp--this-dir))
(defconst tp--ccdir (expand-file-name "modules/lang/cc/" tp--repo))
(defconst tp--root (expand-file-name "apex-ccpair-test/" temporary-file-directory))

(let ((ccdir tp--ccdir))
  (dolist (f '("treemacs/cc-treemacs-com.el"
               "treemacs/cc-treemacs-clang.el"
               "treemacs/cc-treemacs-cpp.el"
               "cc-treemacs.el"))
    (load (concat ccdir f))))

;;; Fixture

(when (file-exists-p tp--root) (delete-directory tp--root t))
(defconst tp--proj (expand-file-name "proj/" tp--root))
(make-directory tp--proj t)
(make-directory (expand-file-name "empty/" tp--root) t)
(dolist (f '("Foo.h" "Foo.c"))
  (write-region "" nil (expand-file-name f tp--proj) nil 0))
(dolist (f '("Bar.h" "Bar.cpp"))
  (write-region "" nil (expand-file-name f tp--proj) nil 0))
(dolist (f '("Lone.h" "notes.txt"))
  (write-region "" nil (expand-file-name f tp--proj) nil 0))
(dolist (f '("Both.h" "Both.c" "Both.cpp"))
  (write-region "" nil (expand-file-name f tp--proj) nil 0))
(dolist (f '("Hpp.h" "Hpp.hpp" "Hpp.cpp"))
  (write-region "" nil (expand-file-name f tp--proj) nil 0))
(defconst tp--fooh (expand-file-name "Foo.h" tp--proj))
(defconst tp--fooc (expand-file-name "Foo.c" tp--proj))
(defconst tp--barh (expand-file-name "Bar.h" tp--proj))
(defconst tp--barcpp (expand-file-name "Bar.cpp" tp--proj))
(defconst tp--loneh (expand-file-name "Lone.h" tp--proj))
(defconst tp--txt (expand-file-name "notes.txt" tp--proj))
(defconst tp--bothh (expand-file-name "Both.h" tp--proj))
(defconst tp--bothc (expand-file-name "Both.c" tp--proj))
(defconst tp--bothcpp (expand-file-name "Both.cpp" tp--proj))
(defconst tp--hpph (expand-file-name "Hpp.h" tp--proj))
(defconst tp--hpphpp (expand-file-name "Hpp.hpp" tp--proj))
(defconst tp--hppcpp (expand-file-name "Hpp.cpp" tp--proj))

;;; Helpers: the treemacs right-click faked

(defvar tp--path nil)
(defvar tp--refresh 0)

(defun tp--click (path)
  "Capture the click at PATH with the treemacs stubs in place."
  (cl-letf* ((tp--path path)
             ((symbol-function 'treemacs-node-at-point) (lambda () 'btn))
             ((symbol-function 'treemacs-button-get)
              (lambda (_btn prop) (when (eq prop :path) tp--path)))
             ((symbol-function 'treemacs--parent-dir)
              (lambda (p) (file-name-directory p)))
             ((symbol-function 'treemacs-project-at-point) (lambda () nil)))
    (eeq/cc--click-at-point)))

(defun tp--menu (path)
  "Call the menu builder with the right-click faked onto PATH."
  (cl-letf* ((tp--path path)
             ((symbol-function 'treemacs-node-at-point) (lambda () 'btn))
             ((symbol-function 'treemacs-button-get)
              (lambda (_btn prop) (when (eq prop :path) tp--path)))
             ((symbol-function 'treemacs--parent-dir)
              (lambda (p) (file-name-directory p)))
             ((symbol-function 'treemacs-project-at-point) (lambda () nil)))
    (eeq/cc--treemacs-cproject-menu)))

;;; A. Pair resolution (direct, per language)

(tp--ok "A1 source click via C: header first"
        (equal (eeq/cc--pair-files
                (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--fooc)))
               (list tp--fooh tp--fooc)))
(tp--ok "A2 header click via C: header first"
        (equal (eeq/cc--pair-files
                (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--fooh)))
               (list tp--fooh tp--fooc)))
(tp--ok "A3 source click via C++"
        (equal (eeq/cc--pair-files
                (eeq/cc--lang-click-pair eeq/cc--lang-cpp (tp--click tp--barcpp)))
               (list tp--barh tp--barcpp)))
(tp--ok "A4 both sources: each language sees only its own"
        (and (equal (eeq/cc--pair-files
                     (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--bothh)))
                    (list tp--bothh tp--bothc))
             (equal (eeq/cc--pair-files
                     (eeq/cc--lang-click-pair eeq/cc--lang-cpp (tp--click tp--bothh)))
                    (list tp--bothh tp--bothcpp))))
(tp--ok "A5 lone header: nil for both languages"
        (and (null (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--loneh)))
             (null (eeq/cc--lang-click-pair eeq/cc--lang-cpp (tp--click tp--loneh)))))
(tp--ok "A6 non-C extension: nil"
        (null (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--txt))))
(tp--ok "A7 no extension: nil"
        (null (eeq/cc--lang-click-pair
               eeq/cc--lang-cpp (tp--click (expand-file-name "noext" tp--proj)))))
(tp--ok "A8 C does not claim C++ sources and vice versa"
        (and (null (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--barcpp)))
             (null (eeq/cc--lang-click-pair eeq/cc--lang-cpp (tp--click tp--fooc)))))
(tp--ok "A9 source click gathers every header variant"
        (equal (eeq/cc--pair-files
                (eeq/cc--lang-click-pair eeq/cc--lang-cpp (tp--click tp--hppcpp)))
               (list tp--hpph tp--hpphpp tp--hppcpp)))
(tp--ok "A10 pair label format"
        (equal (eeq/cc--pair-label
                (eeq/cc--lang-click-pair eeq/cc--lang-c (tp--click tp--fooc)))
               "Foo.h + Foo.c"))
(tp--ok "A11 abstract: pure virtual has no base body"
        (eq (condition-case nil
               (progn (eeq/cc--lang-click-pair
                       (make-eeq/cc--lang :name "bare") (tp--click tp--fooc))
                      'base-body-ran)
             (cl-no-applicable-method 'no-applicable-method))
            'no-applicable-method))

;;; B. Menu building

(tp--ok "B1 pair half: three items"
        (= (length (tp--menu tp--fooc)) 3))
(tp--ok "B2 delete label exact"
        (equal (aref (nth 2 (tp--menu tp--fooc)) 0)
               "Delete C Module: Foo.h + Foo.c"))
(tp--ok "B3 header half also gets delete"
        (= (length (tp--menu tp--fooh)) 3))
(tp--ok "B4 lone C file: no delete item"
        (= (length (tp--menu tp--loneh)) 2))
(tp--ok "B5 non-C file in C folder: no delete item"
        (= (length (tp--menu tp--txt)) 2))
(tp--ok "B6 directory node: no delete item"
        (= (length (tp--menu tp--proj)) 2))
(tp--ok "B7 empty dir bootstrap gate still open"
        (= (length (tp--menu (expand-file-name "empty/" tp--root))) 2))
(tp--ok "B8 both sources: one delete item per language"
        (and (= (length (tp--menu tp--bothh)) 4)
             (equal (aref (nth 2 (tp--menu tp--bothh)) 0)
                    "Delete C Module: Both.h + Both.c")
             (equal (aref (nth 3 (tp--menu tp--bothh)) 0)
                    "Delete C++ Class: Both.h + Both.cpp")))

;;; C. The delete command itself

(defun tp--delete (cmd path answer)
  "Run the delete command CMD for PATH with ANSWER at the y/n prompt."
  (cl-letf* ((tp--path path)
             ((symbol-function 'treemacs-node-at-point) (lambda () 'btn))
             ((symbol-function 'treemacs-button-get)
              (lambda (_btn prop) (when (eq prop :path) tp--path)))
             ((symbol-function 'treemacs--parent-dir)
              (lambda (p) (file-name-directory p)))
             ((symbol-function 'treemacs-project-at-point) (lambda () nil))
             ((symbol-function 'treemacs-refresh)
              (lambda () (cl-incf tp--refresh)))
             ((symbol-function 'yes-or-no-p) (lambda (_q) answer)))
    (funcall cmd)))

;; C1-C3: clean buffers, confirmed -- the happy path.
(let ((bh (find-file-noselect tp--fooh))
      (bc (find-file-noselect tp--fooc))
      (before tp--refresh))
  (let ((delete-by-moving-to-trash nil))
    (tp--delete #'eeq/cc-treemacs-delete-c-module tp--fooh t))
  (tp--ok "C1 confirmed: both files gone"
          (not (or (file-exists-p tp--fooh) (file-exists-p tp--fooc))))
  (tp--ok "C2 confirmed: visiting buffers killed"
          (not (or (buffer-live-p bh) (buffer-live-p bc))))
  (tp--ok "C3 confirmed: view refresh called"
          (= tp--refresh (1+ before))))

;; C4-C5: declined -- nothing happens.
(let ((bh (find-file-noselect tp--barh))
      (before tp--refresh))
  (let ((delete-by-moving-to-trash nil))
    (tp--delete #'eeq/cc-treemacs-delete-cpp-class tp--barcpp nil))
  (tp--ok "C4 declined: files intact"
          (and (file-exists-p tp--barh) (file-exists-p tp--barcpp)))
  (tp--ok "C5 declined: no refresh, buffer alive"
          (and (= tp--refresh before) (buffer-live-p bh))))

;; C6-C7: modified buffer aborts before any question.
(let ((bh (find-file-noselect tp--bothh))
      (bc (find-file-noselect tp--bothc)))
  (with-current-buffer bh (insert "x"))          ; unsaved changes
  (let ((err (condition-case nil
                 (progn (tp--delete #'eeq/cc-treemacs-delete-c-module
                                   tp--bothh t)
                        'no-error)
               (user-error 'user-error))))
    (tp--ok "C6 modified buffer: user-error" (eq err 'user-error)))
  (tp--ok "C7 modified buffer: nothing deleted"
          (and (file-exists-p tp--bothh) (file-exists-p tp--bothc)
               (file-exists-p tp--bothcpp)
               (buffer-live-p bh) (buffer-live-p bc))))

;; C8: counterpart vanished between menu and click -- re-resolved,
;; lone file, refuse.
(let ((err (condition-case nil
               (progn (tp--delete #'eeq/cc-treemacs-delete-c-module
                                  tp--loneh t)
                      'no-error)
             (user-error 'user-error))))
  (tp--ok "C8 lone half (no counterpart): user-error" (eq err 'user-error)))

;; C9: directory node clicked -- no pair, refuse.
(let ((err (condition-case nil
               (progn (tp--delete #'eeq/cc-treemacs-delete-c-module
                                  tp--proj t)
                      'no-error)
             (user-error 'user-error))))
  (tp--ok "C9 directory node: user-error" (eq err 'user-error)))

;;; D. The language subclasses

(tp--ok "D1 two languages registered, C before C++"
        (and (= (length eeq/cc--treemacs-langs) 2)
             (string= (eeq/cc--lang-source-ext (nth 0 eeq/cc--treemacs-langs)) "c")
             (string= (eeq/cc--lang-source-ext (nth 1 eeq/cc--treemacs-langs)) "cpp")))
(tp--ok "D2 inheritance: both are eeq/cc--lang, distinct types"
        (and (eeq/cc--lang-p eeq/cc--lang-c)
             (eeq/cc--lang-p eeq/cc--lang-cpp)
             (not (eeq/cc--clang-p eeq/cc--lang-cpp))))
(tp--ok "D3 menu: lang data drives the items"
        (and (equal (aref (nth 0 (tp--menu tp--fooc)) 0) "New C Module")
             (equal (aref (nth 1 (tp--menu tp--fooc)) 0) "New C++ Class")
             (eq (aref (nth 0 (tp--menu tp--fooc)) 1) #'eeq/cc-treemacs-new-module)
             (eq (aref (nth 1 (tp--menu tp--fooc)) 1) #'eeq/cc-treemacs-new-class)))
(tp--ok "D4 C uses the base no-op skeletons"
        (and (null (eeq/cc--lang-skeleton-header eeq/cc--lang-c "x.h"))
             (null (eeq/cc--lang-skeleton-source eeq/cc--lang-c "x.c"))))
(tp--ok "D5 each language declares its own source-exts"
        (and (equal (eeq/cc--lang-source-exts eeq/cc--lang-c) '("c"))
             (equal (eeq/cc--lang-source-exts eeq/cc--lang-cpp)
                    '("cpp" "cc" "cxx"))))

(defvar tp--snippets nil)
(defun tp--create (lang path name)
  "Run LANG's create command at PATH, stubbed to answer NAME."
  (cl-letf* ((tp--path path)
             ((symbol-function 'treemacs-node-at-point) (lambda () 'btn))
             ((symbol-function 'treemacs-button-get)
              (lambda (_btn prop) (when (eq prop :path) tp--path)))
             ((symbol-function 'treemacs--parent-dir)
              (lambda (p) (file-name-directory p)))
             ((symbol-function 'treemacs-project-at-point) (lambda () nil))
             ((symbol-function 'read-string)
              (lambda (_prompt &optional _init) name))
             ((symbol-function 'eeq/cc-insert-snippet)
              (lambda (key) (push key tp--snippets) nil)))
    (funcall (eeq/cc--lang-command lang))))

;; D6: C creation lands .h + .c, zero skeleton extras.
(let ((dir (expand-file-name "cnew/" tp--root))
      (tp--snippets nil))
  (make-directory dir t)
  (tp--create eeq/cc--lang-c dir "Mod")
  (tp--ok "D6 C create: .h + .c on disk, no skeleton extras"
          (and (file-exists-p (expand-file-name "Mod.h" dir))
               (file-exists-p (expand-file-name "Mod.c" dir))
               (not (file-exists-p (expand-file-name "Mod.cpp" dir)))
               (null tp--snippets))))

;; D7: C++ creation lands .h + .cpp, class then cppdefs (header first).
(let ((dir (expand-file-name "cppnew/" tp--root))
      (tp--snippets nil))
  (make-directory dir t)
  (tp--create eeq/cc--lang-cpp dir "Obj")
  (tp--ok "D7 C++ create: .h + .cpp on disk, class+cppdefs dispatched"
          (and (file-exists-p (expand-file-name "Obj.h" dir))
               (file-exists-p (expand-file-name "Obj.cpp" dir))
               (not (file-exists-p (expand-file-name "Obj.c" dir)))
               (equal tp--snippets '("cppdefs" "class")))))

;; D8: deleting the C++ class leaves the C module's files alone.
;; (C6's aborted test left Both.h's buffer modified on purpose; discard
;; that leftover first -- this is fixture hygiene, not module behavior.)
(let ((bh (find-buffer-visiting tp--bothh))
      (before tp--refresh))
  (when bh (with-current-buffer bh (set-buffer-modified-p nil)))
  (let ((delete-by-moving-to-trash nil))
    (tp--delete #'eeq/cc-treemacs-delete-cpp-class tp--bothcpp t))
  (tp--ok "D8 C++ delete: only the C++ unit goes"
          (and (not (or (file-exists-p tp--bothh)
                        (file-exists-p tp--bothcpp)))
               (file-exists-p tp--bothc)
               (= tp--refresh (1+ before)))))

;;; Report

(message "cc pair tests: %d pass, %d fail" tp--pass tp--fail)
(kill-emacs (if (zerop tp--fail) 0 1))

;;; cc-pair-test.el ends here
