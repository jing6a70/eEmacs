;;; ekeybind.el --- treemacs custom-function key bindings -*- lexical-binding: t; -*-
;; /modules/display/treemacs/ekeybind.el
;; Loaded by estart.el.
;;
;; Only key bindings for treemacs's custom functions live here.  The keys
;; remain global; the functions themselves require treemacs when invoked,
;; so the package stays lazily loaded.

;;; Code:

(declare-function eeq/treemacs-toggle "treemacs-project" (&optional arg))
(declare-function eeq/treemacs-add-current-project "treemacs-project" ())

(keymap-set global-map "C-c t" #'eeq/treemacs-toggle)
(keymap-set global-map "C-c T" #'eeq/treemacs-add-current-project)

;;; ekeybind.el ends here
