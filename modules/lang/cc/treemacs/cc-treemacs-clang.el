;;; cc-treemacs-clang.el --- CProject C subclass: the C language -*- lexical-binding: t; -*-
;; /modules/lang/cc/treemacs/cc-treemacs-clang.el
;;
;; C'S SUBCLASS of cc-treemacs-com.el's language base class.
;; Implements the C side of the base's pure-virtual interface: the
;; .c claim (lang-source-exts), C's own matching of .h + .c
;; (lang-click-pair) and C's delete (lang-delete -> the base's
;; shared contract).  Creation needs no override: C's skeleton IS
;; the base default (auto-insert's guard + wired include).
;; The singleton instance, its registration and the public
;; commands live in ../cc-treemacs.el, the single assembly file.

;;; Code:

(require 'cl-lib)                             ; cl-defstruct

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

;;; The C language

(cl-defstruct (eeq/cc--clang (:include eeq/cc--lang))
  "The C language of the CProject menu.
The base pair flow with nothing added: C's skeleton IS the
base's no-op hooks.  C's own extras later = one cl-defmethod on
eeq/cc--clang, nothing else changes.")

(defconst eeq/cc--clang-source-exts '("c")
  "The source extensions a C module consists of.")

(cl-defmethod eeq/cc--lang-source-exts ((_lang eeq/cc--clang))
  "C modules claim the .c family."
  eeq/cc--clang-source-exts)

(cl-defmethod eeq/cc--lang-click-pair ((_lang eeq/cc--clang) click)
  "C's matching: the clicked .c (or .h) plus its same-basename
counterpart, every file on disk.
Clicked one of C's sources -> gather the headers; clicked a
header -> gather C's sources.  nil on directories, non-C files,
and lone files -- a lone file is treemacs' own single-file delete
business."
  (when-let* ((path (unless (file-directory-p (eeq/cc--click-path click))
                      (eeq/cc--click-path click)))
              (ext (file-name-extension path))
              (base (file-name-sans-extension path)))
    (cond ((member ext eeq/cc--clang-source-exts)
           (when-let* ((headers (eeq/cc--pair-existing
                                 base eeq/cc--pair-header-exts)))
             (make-eeq/cc--pair :files (append headers (list path)))))
          ((member ext eeq/cc--pair-header-exts)
           (when-let* ((sources (eeq/cc--pair-existing
                                 base eeq/cc--clang-source-exts)))
             (make-eeq/cc--pair :files (cons path sources)))))))

(cl-defmethod eeq/cc--lang-delete ((lang eeq/cc--clang) click)
  "C's delete: NAME.h + NAME.c go as one unit.
Nothing here is C-specific past the extensions -- the shared
contract (eeq/cc--pair-delete-flow, in the base) does the rest."
  (if-let* ((pair (eeq/cc--lang-click-pair lang click)))
      (eeq/cc--pair-delete-flow pair)
    (user-error "Right-click on one half of a C module pair")))

(provide 'cc-treemacs-clang)
;;; cc-treemacs-clang.el ends here
