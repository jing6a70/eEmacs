;;; theme.el --- 主题加载 -*- lexical-binding: t; -*-
;; /core/theme.el

;;; Code:

;; 加载主题: doom-dracula
;; 依次尝试 doom-dracula -> doom-one -> modus-vivendi-tinted -> tsdh-dark
(unless (ignore-errors (load-theme 'doom-dracula t))
  (unless (ignore-errors (load-theme 'doom-one t))
    (unless (ignore-errors (load-theme 'modus-vivendi-tinted t))
      (message "ApexInfo: no available theme found. Falling back to tsdh-dark.")
      (load-theme 'tsdh-dark t))))

(provide 'theme)
;;; theme.el ends here
