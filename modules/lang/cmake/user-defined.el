;;; user-defined.el --- cmake custom functions -*- lexical-binding: t; -*-
;; /modules/lang/cmake/user-defined.el
;; Loaded by estart.el.
;;
;; Build glue for the git + cmake workflow, in five sections:
;;   1. Where are we?    pure filesystem queries
;;   2. The DB bridge    compile_commands.json visibility for clangd
;;   3. Command strings  what `compile' actually runs
;;   4. The runner       `compile', and what follows a configure
;;   5. Entry points     the hook body and the C-c m commands
;;
;; Everything here is CMake-aware and self-limiting: outside a CMake
;; project these functions do nothing.  eglot is used opportunistically
;; and guarded with fboundp, so this module also works when the
;; eglot-lsp / cc modules are not loaded.

;;; Code:

;; Byte-compiler declarations only: project.el is reachable through
;; autoloads, eglot is optional at runtime (fboundp-guarded below).
(declare-function project-root "project" (project))
(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot-reconnect "eglot" (server &optional interactive))

;;; 1. Where are we?  Pure filesystem queries.

(defconst eeq/cmake--build-dir-names
  '("build" "Build" "builddir" "cmake-build-debug" "cmake-build-release")
  "Legacy in-project build directory candidates, relative to the
CMake root.  Only recognized when they already exist, so projects
created before the Qt-style scheme (see `eeq/cmake--build-dir')
keep building in place.")

(defvar eeq/cmake-arch nil
  "Instruction-set tag in build directory names (x86, arm, riscv, ...).
nil (the default) derives it from the host via `system-configuration':
x86_64 / i?86 -> x86, aarch64 / arm* -> arm, riscv* -> riscv, anything
else -> the raw value.  Set it through .dir-locals.el to select a cross
target for a whole project (this file is project-local, so it is safe
to auto-apply):

  ((nil . ((eeq/cmake-arch . \"riscv\"))))")

(put 'eeq/cmake-arch 'safe-local-variable #'stringp)

(defun eeq/cmake--arch-tag ()
  "Instruction-set tag for build directory names.
`eeq/cmake-arch' when set (see its docstring for the .dir-locals
recipe); the simplified host `system-configuration' otherwise."
  (or eeq/cmake-arch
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

An explicitly set `eeq/cmake-arch' is authoritative: it names the
kit, and its directory is used existing or not.  Otherwise (the
host-derived arch) an existing directory always wins over a new
default, so a project is never handed a second build tree by
accident.  Priority:
 1. the parent directory matching the current arch exactly;
 2. the only build-<project>-* directory in the parent (one-kit
    project -- two or more are ambiguous, skip to the next rule);
 3. a legacy in-project directory (`eeq/cmake--build-dir-names'):
    projects from before this scheme keep building in place until
    their old directory is wiped;
 4. the arch-named default; created on first configure."
  (let* ((parent (file-name-directory (directory-file-name root)))
         (project (file-name-nondirectory (directory-file-name root)))
         (prefix (concat "build-" project "-"))
         (arch (eeq/cmake--arch-tag)))
    (if eeq/cmake-arch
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
            (dolist (candidate eeq/cmake--build-dir-names)
              (when (file-directory-p (expand-file-name candidate root))
                (throw 'found (expand-file-name candidate root)))))
          (expand-file-name (concat prefix arch) parent)))))    ; 4. default

(defun eeq/cmake--configured-p (build)
  "Non-nil when BUILD holds a CMakeCache.txt, i.e. cmake ran there before."
  (file-exists-p (expand-file-name "CMakeCache.txt" build)))

;;; 2. The DB bridge: compile_commands.json visibility for clangd.

(defvar eeq/cmake--warned-roots (make-hash-table :test #'equal)
  "CMake roots already warned once about a missing compilation DB.")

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
once per project (see `eeq/cmake--warned-roots') and point at the
C-c m c command instead."
  (let ((build (eeq/cmake--build-dir root)))
    (if (eeq/cmake--link-db root build)
        t
      (unless (gethash root eeq/cmake--warned-roots)
        (puthash root t eeq/cmake--warned-roots)
        (display-warning 'clangd (eeq/cmake--missing-db-message root build)))
      nil)))

;;; 3. Command strings: what `compile' actually runs.

(defvar eeq/cmake-configure-args nil
  "Extra flags for cmake configure, as a list of strings.
Joined verbatim (no shell quoting, so ~ and $HOME expand as usual)
into `eeq/cmake--configure-command'.  Typically a cross toolchain,
paired with `eeq/cmake-arch' via .dir-locals.el:

  ((nil . ((eeq/cmake-arch . \"riscv\")
           (eeq/cmake-configure-args
            . (\"-DCMAKE_TOOLCHAIN_FILE=~/x-tools/riscv.cmake\")))))")

(put 'eeq/cmake-configure-args 'safe-local-variable
     (lambda (args) (and (listp args) (null (memq nil (mapcar #'stringp args))))))

(defun eeq/cmake--configure-command (build)
  "Shell command configuring BUILD with the compilation DB exported.
`eeq/cmake-configure-args' (typically a toolchain flag, see its
docstring) is appended when set."
  (concat
   (format "cmake -B %s -DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
           (shell-quote-argument build))
   (and eeq/cmake-configure-args
        (concat " " (string-join eeq/cmake-configure-args " ")))
   " ."))

(defun eeq/cmake--build-command (build &optional configuring)
  "Shell command building BUILD.
With CONFIGURING, chain the configure step in front: a fresh build
directory is configured first, which also exports the compilation DB."
  (let ((command (format "cmake --build %s" (shell-quote-argument build))))
    (if configuring
        (concat (eeq/cmake--configure-command build) " && " command)
      command)))

(defun eeq/cmake--test-command (build &optional configuring)
  "Shell command running the tests in BUILD.
With CONFIGURING, configure and build are chained in front, so the
test binaries exist before ctest runs."
  (let ((command (format "ctest --test-dir %s --output-on-failure"
                         (shell-quote-argument build))))
    (if configuring
        (concat (eeq/cmake--build-command build t) " && " command)
      command)))

;;; 4. The runner: `compile', and what follows a configure.

(defvar-local eeq/cmake--configure-root nil
  "In a compilation buffer: project being configured.
Set by `eeq/cmake--compile', consumed by `eeq/cmake--configure-finished'
when cmake finishes.  nil in every other buffer.")

(defvar-local eeq/cmake--configure-build nil
  "In a compilation buffer: build directory of `eeq/cmake--configure-root'.")

(defun eeq/cmake--compile (root build command &optional configuring)
  "Run COMMAND in ROOT via `compile'.
With CONFIGURING, arm the compilation buffer: when the run finishes
successfully, `eeq/cmake--configure-finished' links the compilation
DB into ROOT and reconnects eglot sessions there."
  (let ((default-directory root))
    (let ((cbuf (compile command)))
      (when (and configuring (bufferp cbuf))
        (with-current-buffer cbuf
          (setq-local eeq/cmake--configure-root root
                      eeq/cmake--configure-build build))))))

(defun eeq/cmake--configure-finished (buf msg)
  "For `compilation-finish-functions': BUF finished with MSG.
Applies only to runs armed by `eeq/cmake--compile': on success, link
the compilation DB into the project root and reconnect eglot under
it."
  (when (and (buffer-live-p buf) (string-search "finished" msg))
    (with-current-buffer buf
      (when-let* ((root eeq/cmake--configure-root)
                  (build eeq/cmake--configure-build))
        (if (eeq/cmake--link-db root build)
            (progn
              (message "compile_commands.json ready; reconnecting eglot")
              (eeq/cmake--reconnect-eglot root))
          (display-warning
           'clangd
           "cmake finished without writing compile_commands.json; \
clangd keeps guessing flags."))))))

(defun eeq/cmake--reconnect-eglot (root)
  "Reconnect eglot sessions in buffers under ROOT.
No-op when eglot is not loaded (fboundp-guarded, so this module never
requires eglot-lsp / cc).  clangd reads the compilation DB once at startup,
so a fresh DB only takes effect after a reconnect."
  (when (fboundp 'eglot-managed-p)
    (dolist (buf (buffer-list))
      (with-current-buffer buf
        (when (and buffer-file-name
                   (file-in-directory-p buffer-file-name root)
                   (eglot-managed-p))
          (ignore-errors
            (when-let* ((server (eglot-current-server)))
              (eglot-reconnect server))))))))

;;; 5. Entry points: the hook body and the C-c m commands.

(defun eeq/cmake-setup-buffer ()
  "CMake preflight for the current buffer (hook body; never signals).
In a CMake project: default `compile-command' to `cmake --build' so
`M-x compile', `M-x recompile' and `C-x p c' just work, then make the
compilation DB visible to clangd.  Buffers outside any CMake project
are untouched."
  (ignore-errors
    (when-let* ((root (eeq/cmake--root)))
      (let ((build (eeq/cmake--build-dir root)))
        (setq-local compile-command
                    (eeq/cmake--build-command
                     build (not (eeq/cmake--configured-p build))))
        (eeq/cmake--ensure-db root)))))

(defun eeq/cmake-configure ()
  "Configure the CMake project, exporting the compilation DB for clangd.
Runs cmake -B <build> with CMAKE_EXPORT_COMPILE_COMMANDS=ON; on
success the DB is linked into the project root and eglot sessions
under it reconnect.  Safe to re-run after editing CMakeLists.txt:
cmake reconfigures in place, and the fresh DB replaces a stale link."
  (interactive)
  (let* ((root (eeq/cmake--root-or-error))
         (build (eeq/cmake--build-dir root)))
    (eeq/cmake--compile root build (eeq/cmake--configure-command build) t)))

(defun eeq/cmake-build ()
  "Build the CMake project.
A build directory without a cache is configured first, which also
exports the compilation DB."
  (interactive)
  (let* ((root (eeq/cmake--root-or-error))
         (build (eeq/cmake--build-dir root))
         (configuring (not (eeq/cmake--configured-p build))))
    (eeq/cmake--compile root build
                        (eeq/cmake--build-command build configuring)
                        configuring)))

(defun eeq/cmake-test ()
  "Run the tests of the CMake project with ctest.
A build directory without a cache is configured and built first."
  (interactive)
  (let* ((root (eeq/cmake--root-or-error))
         (build (eeq/cmake--build-dir root))
         (configuring (not (eeq/cmake--configured-p build))))
    (eeq/cmake--compile root build
                        (eeq/cmake--test-command build configuring)
                        configuring)))

;;; user-defined.el ends here
