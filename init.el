;;; init.el --- 启动入口 -*- lexical-binding: t; -*-
;; /init.el
;;
;; ┌─┐┌─┐┬─┐┌─┐┌─┐  ┌─┐┬ ┬┌─┐┬  ┌─┐┌─┐
;; ├─┘├┤ ├┬┘├┤ ├┤   ├─┤│ │├─┤│  ├┤ └─┐
;; ┴  └─┘┴└─└  └─┘  ┴ ┴└─┘┴ ┴┴─┘└─┘└─┘
;;         A P E X   E M A C S

;;; Code:

;;; 定位与 customize

;; 设置user-emacs-directory
(setq user-emacs-directory
      (file-name-as-directory
       (file-truename (file-name-directory (or load-file-name buffer-file-name)))))

;; 将 M-x customize 的写入定向到独立文件
(setq custom-file (expand-file-name ".config-auto.el" user-emacs-directory))
(load custom-file 'noerror) ;; 存在则加载, 不存在静默忽略

;;; 启动期性能

;; 加载期关闭文件名处理器(tramp/自动解压等 handler)并放宽 GC 触发比例,
;; 全部加载完成后由 emacs-startup-hook 统一恢复(Doom 同款手法)。
;; 前提: 启动路径上没有 .gz 依赖(模块与 elpa 包均为 .el/.elc),
;; handler 关闭期间不会自动解压 .gz。
(defvar eeq/saved-file-name-handler-alist file-name-handler-alist)
(setq file-name-handler-alist nil)
(setq gc-cons-percentage 0.6)

;;; 模块加载

;; 模块清单: 启用哪些模块的唯一事实来源.
;; 模块以目录为单位: modules/<分类>/<模块>/config.el, feature 为 config-<模块>.
;; 新增模块 = 建目录 + 此处登记一项.
;; config 分类 = Emacs 内置功能的调优(原 core/ 的职责), 必须排最前:
;;   elpa 注册包源, 其余模块的 :ensure t 依赖它.
;; 主题: 全部列在下面, 生效的那个不注释、其余 ;; 注释掉, 换主题 = 交换注释;
;;   新增主题 = 复制一个 modules/config/theme-<名>/ 模块 + 在此登记一行.
(defconst eeq/module-manifest
  '((config      . (elpa view edit suppress compat
                    theme-dracula            ; ← 当前生效
                    ;; theme-doom-one
                    ;; theme-modus           ; 需 Emacs 29+
                    ;; theme-tsdh            ; 零依赖兜底
                    keybindings))            ; 个人键位, config 末位收尾
    (completion  . (vertico corfu yasnippet))
    (editor      . (undo-tree hungry-delete multi-edit))
    (display     . (dashboard treemacs))
    (tools       . (magit dape eat))
    (lang        . (lsp cc)))
  "启用模块清单: (分类 . 模块名列表), 对应 modules/<分类>/<模块>/.
类间与类内均按出现顺序加载; config 先于 lang(键位与补全后端的挂载有依赖).")

(defun eeq/module-category (module)
  "Return the category of MODULE per `eeq/module-manifest', or signal."
  (or (catch 'found
        (dolist (group eeq/module-manifest)
          (when (memq module (cdr group))
            (throw 'found (car group)))))
      (error "module %s is not in eeq/module-manifest" module)))

(defun eeq/load-module (module)
  "Idempotently load MODULE, resolving its category via the manifest.
Also the cross-module dependency helper: e.g. (eeq/load-module 'lsp)
from the cc module is a no-op once lsp has loaded.

The module file is modules/<category>/<module>/config.el, feature
config-<module>.  A registered module with no file at all is an error (a
manifest typo must be loud); an eval failure inside the module warns
and continues (one broken module must not abort the rest)."
  (let* ((dir (expand-file-name (symbol-name (eeq/module-category module))
                                (expand-file-name "modules" user-emacs-directory)))
         (name (symbol-name module))
         (config (expand-file-name (concat name "/config.el") dir)))
    (if (file-exists-p config)
        (condition-case err
            (require (intern (concat "config-" name)) config)
          (error (display-warning 'startup
                                   (format "module %s failed: %s"
                                           name (error-message-string err)))))
      (error "manifest lists %s, but %s does not exist" module config))))

(defun eeq/load-modules ()
  "Load every module in `eeq/module-manifest', in order."
  (dolist (group eeq/module-manifest)
    (dolist (module (cdr group))
      (eeq/load-module module))))

(eeq/load-modules)

;;; 收尾

;; 启动emacs server => 如果发现systemd已启动则跳过
(require 'server)
(unless (or noninteractive
            (daemonp)
            (server-running-p))
  (server-start))

;; 启动完成: 恢复 GC 与文件名处理器, 并报告耗时(优化要可观测).
;; 恢复 file-name-handler-alist 用"合并"而非覆盖: 模块加载期间若有包
;; (tramp 等)往表里注册了新 handler, 覆盖会把它们清掉; 合并则两全.
;; 注意: emacs-startup-hook 只在交互式启动时运行(batch 不跑),
;; 批量冒烟里 GC 维持启动值, 对短命进程无害.
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024)
                  gc-cons-percentage 0.1)
            (setq file-name-handler-alist
                  (delete-dups
                   (append file-name-handler-alist
                           eeq/saved-file-name-handler-alist)))
            (message "Apex Emacs ready in %s (%d GCs)"
                     (emacs-init-time) gcs-done)))

(provide 'init)
;;; init.el ends here
