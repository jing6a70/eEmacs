;;; init.el --- 启动入口 -*- lexical-binding: t; -*-
;; /init.el
;;
;; ┌─┐┌─┐┬─┐┌─┐┌─┐  ┌─┐┬ ┬┌─┐┬  ┌─┐┌─┐
;; ├─┘├┤ ├┬┘├┤ ├┤   ├─┤│ │├─┤│  ├┤ └─┐
;; ┴  └─┘┴└─└  └─┘  ┴ ┴└─┘┴ ┴┴─┘└─┘└─┘
;;         A P E X   E M A C S

;;; Code:

;; 设置user-emacs-directory
(setq user-emacs-directory
      (file-name-as-directory
       (file-truename (file-name-directory (or load-file-name buffer-file-name)))))

;; 将 M-x customize 的写入定向到独立文件
(setq custom-file (expand-file-name ".config-auto.el" user-emacs-directory))
(load custom-file 'noerror) ;; 存在则加载, 不存在静默忽略

;; 注册core子目录
(defconst core-dir (expand-file-name "core" user-emacs-directory))

;; 加载core子目录配置
(mapc (lambda (module)
        (load (expand-file-name module core-dir) nil t))
      '("elpa" "view" "edit" "theme" "suppress" "compat"))

;; 模块清单: 启用哪些模块的唯一事实来源.
;; 模块以目录为单位: modules/<分类>/<模块>/{config.el, README.org},
;; config.el 的 feature 为 config-<模块>; 旧式单文件 use-<模块>.el 仍兼容,
;; 逐个迁移完成后可删除回退分支.
(defconst my/module-manifest
  '((completion . (vertico corfu yasnippet))
    (editor     . (undo-tree hungry-delete multi-edit))
    (ui         . (dashboard treemacs))
    (tools      . (magit dape eat))
    (lang       . (lsp cc)))
  "启用模块清单: (分类 . 模块名列表), 对应 modules/<分类>/<模块>/.
类间与类内均按出现顺序加载(completion 先于 lang, 键位与补全后端的挂载有依赖).")

(defun my/module-category (module)
  "Return the category of MODULE per `my/module-manifest', or signal."
  (or (catch 'found
        (dolist (group my/module-manifest)
          (when (memq module (cdr group))
            (throw 'found (car group)))))
      (error "模块 %s 不在 my/module-manifest 里" module)))

(defun my/load-module (module)
  "Idempotently load MODULE, resolving its category via the manifest.
Also the cross-module dependency helper: e.g. (my/load-module 'lsp)
from the cc module is a no-op once lsp has loaded.

Directory style first: modules/<分类>/<模块>/config.el, feature
config-<模块>; legacy fallback: modules/<分类>/use-<模块>.el, feature
use-<模块>.  A registered module with no file at all is an error (a
manifest typo must be loud); an eval failure inside the module warns
and continues (one broken module must not abort the rest)."
  (let* ((dir (expand-file-name (symbol-name (my/module-category module))
                                (expand-file-name "modules" user-emacs-directory)))
         (name (symbol-name module))
         (config (expand-file-name (concat name "/config.el") dir))
         (legacy (expand-file-name (concat "use-" name ".el") dir)))
    (cond
     ((file-exists-p config)
      (condition-case err
          (require (intern (concat "config-" name)) config)
        (error (display-warning 'startup
                                 (format "模块 %s 加载失败: %s"
                                         name (error-message-string err))))))
     ((file-exists-p legacy)
      ;; 旧式按 feature 查找, 需要分类目录在 load-path 里
      (add-to-list 'load-path dir)
      (condition-case err
          (require (intern (concat "use-" name)))
        (error (display-warning 'startup
                                 (format "模块 %s 加载失败: %s"
                                         name (error-message-string err))))))
     (t (error "清单里登记了 %s, 但 %s 与 %s 都不存在" module config legacy)))))

(defun my/load-modules ()
  "Load every module in `my/module-manifest', in order."
  (dolist (group my/module-manifest)
    (dolist (module (cdr group))
      (my/load-module module))))

(my/load-modules)

;; 加载按键绑定配置
(load (expand-file-name "keybindings.el" user-emacs-directory) nil t)

;; 启动emacs server => 如果发现systemd已启动则跳过
(require 'server)
(unless (or noninteractive
            (daemonp)
            (server-running-p))
  (server-start))

;; 设置GC阀值=16M
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

(provide 'init)
;;; init.el ends here
