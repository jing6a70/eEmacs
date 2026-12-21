;;; cc-treemacs-cpp.el --- CProject C++ subclass: the C++ language -*- lexical-binding: t; -*-
;; /modules/lang/cc/treemacs/cc-treemacs-cpp.el
;;
;; C++'S SUBCLASS of cc-treemacs-com.el's language base class.
;; Implements the C++ side of the base's pure-virtual interface: the
;; C++ claim (lang-source-exts), C++'s own matching of .h + its C++
;; sources (lang-click-pair) and C++'s delete (lang-delete -> the
;; base's shared contract).  Creation overrides the two skeleton
;; hooks: the class template below the fresh header's guard, the
;; ctor/dtor definitions after the source's wired include.
;; The singleton instance, its registration and the public
;; commands live in ../cc-treemacs.el, the single assembly file.

;;; Code:

(require 'cl-lib)                             ; cl-defstruct / cl-defmethod

;; The base class first: :include consults the parent struct at
;; macro-expansion time, so this file requires its sibling explicitly
;; (elisp's #include: provide here = the declaration, require = the
;; include).  Loading through ../cc-treemacs.el or estart.el makes
;; this a no-op; in isolation (byte-compile, eval-buffer) it loads
;; com.el directly from this directory.
(require 'cc-treemacs-com
         (expand-file-name "cc-treemacs-com.el"
                           (file-name-directory
                            ;; load: load-file-name; eval-buffer:
                            ;; buffer-file-name; byte-compile:
                            ;; default-directory (the source dir).
                            (or load-file-name buffer-file-name
                                default-directory))))

(declare-function eeq/cc-insert-snippet "cc-yasnippet" (key))

;;; The C++ language

(cl-defstruct (eeq/cc--cpp (:include eeq/cc--lang))
  "The C++ language of the CProject menu.
The base pair flow plus the class skeleton on top.")

(defconst eeq/cc--cpp-source-exts '("cpp" "cc" "cxx")
  "The source extensions a C++ class implementation consists of.")

(cl-defmethod eeq/cc--lang-source-exts ((_lang eeq/cc--cpp))
  "C++ classes claim the whole C++ source family."
  eeq/cc--cpp-source-exts)

(cl-defmethod eeq/cc--lang-click-pair ((_lang eeq/cc--cpp) click)
  "C++'s matching: the clicked C++ source (or .h) plus its
same-basename counterpart, every file on disk.
Clicked one of C++'s sources -> gather the headers; clicked a
header -> gather C++'s sources.  nil on directories, non-C files,
and lone files -- a lone file is treemacs' own single-file delete
business."
  (when-let* ((path (unless (file-directory-p (eeq/cc--click-path click))
                      (eeq/cc--click-path click)))
              (ext (file-name-extension path))
              (base (file-name-sans-extension path)))
    (cond ((member ext eeq/cc--cpp-source-exts)
           (when-let* ((headers (eeq/cc--pair-existing
                                 base eeq/cc--pair-header-exts)))
             (make-eeq/cc--pair :files (append headers (list path)))))
          ((member ext eeq/cc--pair-header-exts)
           (when-let* ((sources (eeq/cc--pair-existing
                                 base eeq/cc--cpp-source-exts)))
             (make-eeq/cc--pair :files (cons path sources)))))))

(cl-defmethod eeq/cc--lang-delete ((lang eeq/cc--cpp) click)
  "C++'s delete: NAME.h + its C++ sources go as one unit.
Nothing here is C++-specific past the extensions -- the shared
contract (eeq/cc--pair-delete-flow, in the base) does the rest."
  (if-let* ((pair (eeq/cc--lang-click-pair lang click)))
      (eeq/cc--pair-delete-flow pair)
    (user-error "Right-click on one half of a C++ class pair")))

(cl-defmethod eeq/cc--lang-skeleton-header ((_lang eeq/cc--cpp) _file)
  "C++ header: the class skeleton below the guard block.
Called with the fresh header's buffer current."
  (goto-char (point-min))
  (when (search-forward "#define" nil t)
    (forward-line 2))
  (eeq/cc-insert-snippet "class"))

(cl-defmethod eeq/cc--lang-skeleton-source ((_lang eeq/cc--cpp) _file)
  "C++ source: ctor/dtor definitions after the wired include.
Called with the fresh source's buffer current."
  (goto-char (point-max))
  (eeq/cc-insert-snippet "cppdefs"))

(provide 'cc-treemacs-cpp)
;;; cc-treemacs-cpp.el ends here
