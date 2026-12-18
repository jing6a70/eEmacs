;;; cmake-locate.el --- cmake: project and build directory queries -*- lexical-binding: t; -*-
;; /modules/lang/cmake/cmake-locate.el
;; Loaded by estart.el.
;;
;; Pure filesystem queries: find the CMake root, resolve the Qt-style
;; out-of-tree build directory, and tell whether it has been configured.

;;; Code:

;;; Declarations

;; Byte-compiler declarations only: project.el is reachable through autoloads.
(declare-function project-current "project" (&optional maybe-prompt dir))
(declare-function project-root "project" (project))

;;; Variables

(defconst cmake--build-dir-names
  '("build" "Build" "builddir" "cmake-build-debug" "cmake-build-release")
  "Legacy in-project build directory candidates, relative to the
CMake root.  Only recognized when they already exist, so projects
created before the Qt-style scheme (see `eeq/cmake--build-dir')
keep building in place.")

(defvar cmake-arch nil
  "Instruction-set tag in build directory names (x86, arm, riscv, ...).
nil (the default) derives it from the host via `system-configuration':
x86_64 / i?86 -> x86, aarch64 / arm* -> arm, riscv* -> riscv, anything
else -> the raw value.  Set it through .dir-locals.el to select a cross
target for a whole project (this file is project-local, so it is safe
to auto-apply):

  ((nil . ((cmake-arch . \"riscv\"))))")

(put 'cmake-arch 'safe-local-variable #'stringp)

;;; Internal

(defun eeq/cmake--arch-tag ()
  "Instruction-set tag for build directory names.
`cmake-arch' when set (see its docstring for the .dir-locals
recipe); the simplified host `system-configuration' otherwise."
  (or cmake-arch
      (cond ((string-match "\\`x86_64\\|\\`i[3-6]86" system-configuration)
             "x86")
            ((string-prefix-p "aarch64" system-configuration) "arm")
            ((string-prefix-p "arm" system-configuration) "arm")
            ((string-prefix-p "riscv" system-configuration) "riscv")
            (t system-configuration))))

(defun eeq/cmake--parent-dir (dir)
  "Parent of directory DIR (\"/a/b/\" -> \"/a/\"), nil at /."
  (let ((parent (file-name-directory (directory-file-name dir))))
    (and parent (not (string= parent dir)) parent)))

(defun eeq/cmake--walk-limit ()
  "Directory the CMakeLists.txt walk must not leave, or nil.
The project.el root -- the git boundary in practice: a CMakeLists.txt
above it belongs to a different checkout, not to this buffer."
  (ignore-errors
    (when-let* ((project (project-current)))
      (file-name-as-directory (project-root project)))))

(defun eeq/cmake--root ()
  "Nearest ancestor of `default-directory' holding a CMakeLists.txt, or nil.
The walk stops at `eeq/cmake--walk-limit' when one is known, so files
outside any CMake tree cost a few stats instead of a climb to /."
  (let ((limit (eeq/cmake--walk-limit))
        (dir (file-name-as-directory (expand-file-name default-directory)))
        found)
    (while (and dir (not found))
      (cond
       ((file-exists-p (expand-file-name "CMakeLists.txt" dir))
        (setq found dir))
       ((and limit (string= dir limit))       ; git boundary: stop here
        (setq dir nil))
       (t
        (setq dir (eeq/cmake--parent-dir dir)))))
    found))

(defun eeq/cmake--root-or-error ()
  "Like `eeq/cmake--root', but signal a user error when not in CMake."
  (or (eeq/cmake--root)
      (user-error "No CMakeLists.txt in or above %s"
                  (abbreviate-file-name default-directory))))

(defun eeq/cmake--build-dir (root)
  "The build directory of the project at ROOT: Qt-style, outside the tree.

  <parent-of-ROOT>/build-<project>-<arch>       e.g.  ../build-foo-x86

An explicitly set `cmake-arch' is authoritative: it names the
kit, and its directory is used existing or not.  Otherwise (the
host-derived arch) an existing directory always wins over a new
default, so a project is never handed a second build tree by
accident.  Priority:
 1. the parent directory matching the current arch exactly;
 2. the only build-<project>-* directory in the parent (one-kit
    project -- two or more are ambiguous, skip to the next rule);
 3. a legacy in-project directory (`cmake--build-dir-names'):
    projects from before this scheme keep building in place until
    their old directory is wiped;
 4. the arch-named default; created on first configure."
  (let* ((parent (file-name-directory (directory-file-name root)))
         (project (file-name-nondirectory (directory-file-name root)))
         (prefix (concat "build-" project "-"))
         (arch (eeq/cmake--arch-tag)))
    (if cmake-arch
        (expand-file-name (concat prefix arch) parent)
      (or (and (file-directory-p (expand-file-name (concat prefix arch) parent))
               (expand-file-name (concat prefix arch) parent))
          (let ((kits (delq nil
                            (mapcar (lambda (dir) (and (file-directory-p dir) dir))
                                    (directory-files parent t
                                                     (concat "\\`"
                                                             (regexp-quote prefix)))))))
            (when (and kits (null (cdr kits)))
              (car kits)))
          (catch 'found                     ; 3. legacy in-project directory
            (dolist (candidate cmake--build-dir-names)
              (when (file-directory-p (expand-file-name candidate root))
                (throw 'found (expand-file-name candidate root)))))
          (expand-file-name (concat prefix arch) parent)))))    ; 4. default

(defun eeq/cmake--configured-p (build)
  "Non-nil when BUILD holds a CMakeCache.txt, i.e. cmake ran there before."
  (file-exists-p (expand-file-name "CMakeCache.txt" build)))

;;; cmake-locate.el ends here
