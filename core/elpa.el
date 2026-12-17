;;; elpa.el --- ELPA 包管理 -*- lexical-binding: t; -*-
;; /core/elpa.el

;;; Code:

;; 配置包仓库
(require 'package)
(add-to-list 'package-archives '("gnu" . "https://elpa.gnu.org/packages/") t)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(add-to-list 'package-archives '("nongnu" . "https://elpa.nongnu.org/nongnu/") t)

;; 初始化 package
(when (version< emacs-version "29")
  (package-initialize))

;; Emacs 29+ 的启动期自动包激活只在交互式启动时发生; noninteractive
;; (emacs --batch / 脚本调用) 下不会, 显式激活一次,
;; 保证批量冒烟测试等场景也能加载第三方包
(when noninteractive (package-activate-all))

(provide 'elpa)
;;; elpa.el ends here
