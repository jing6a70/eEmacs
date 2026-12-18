;;; cmake-db.el --- cmake: compile_commands.json bridge -*- lexical-binding: t; -*-
;; /modules/lang/cmake/cmake-db.el
;; Loaded by estart.el.
;;
;; Make compile_commands.json visible to clangd at the project root.

;;; Code:

;;; Declarations

(declare-function eeq/cmake--build-dir "cmake-locate" (root))

;;; Variables

(defvar cmake--warned-roots (make-hash-table :test #'equal)
  "CMake roots already warned once about a missing compilation DB.")

;;; Internal

(defun eeq/cmake--link-db (root build)
  "Make the compilation DB visible to clangd; non-nil when it is.
clangd searches the parent directories of each source file, so the
compile_commands.json that cmake writes into BUILD must be linked
into ROOT (copied when symlinks are unavailable).  A dangling link at
ROOT, left over from a deleted build directory, is removed first;
anything else already sitting at ROOT is never touched."
  (let ((source (expand-file-name "compile_commands.json" build))
        (link (expand-file-name "compile_commands.json" root)))
    (when (and (file-symlink-p link) (not (file-exists-p link)))
      (delete-file link))                    ; the build directory is gone
    (unless (file-exists-p link)            ; already visible: hands off
      (when (file-exists-p source)           ; nothing to link yet
        (condition-case nil
            (make-symbolic-link (file-relative-name source root) link)
          (file-error (ignore-errors (copy-file source link))))))
    (file-exists-p link)))

(defun eeq/cmake--missing-db-message (root build)
  "Warning text for a project at ROOT with no database in BUILD."
  (format-message
   "No compile_commands.json under %s: clangd is guessing flags, \
completion and xref degrade.\n\
Press `C-c m c' once, or run: cmake -B %s -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
   (abbreviate-file-name root)
   (file-name-nondirectory (directory-file-name build))))

(defun eeq/cmake--ensure-db (root)
  "Make sure clangd sees a compilation DB for the project at ROOT.
Non-nil when one is visible afterwards.  Configuring cmake from a
file-open hook would be too heavy: when nothing can be linked, warn
once per project (see `cmake--warned-roots') and point at the
C-c m c command instead."
  (let ((build (eeq/cmake--build-dir root)))
    (if (eeq/cmake--link-db root build)
        t
      (unless (gethash root cmake--warned-roots)
        (puthash root t cmake--warned-roots)
        (display-warning 'clangd (eeq/cmake--missing-db-message root build)))
      nil)))

;;; cmake-db.el ends here
