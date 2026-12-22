;;; early-init.el --- 最早启动设置 -*- lexical-binding: t; -*-
;; /early-init.el

;;; Code:


;; 启动阶段拉高 GC 阈值 => init.el启动完成后恢复
(setq gc-cons-threshold most-positive-fixnum)

;; Emacs 默认无条件优先加载 .elc: 旧的编译产物会压过新改的源码
;; (2026-12 实际发生过: 过期 init.elc 里还是旧 manifest, 而源码已改).
;; 让 load 永远选两者中较新的; 平时无编译产物, 自然走源码.
(setq load-prefer-newer t)

;; 提前关闭 UI,避免启动时界面闪烁
(menu-bar-mode -1)

;; 关闭滚动条
(scroll-bar-mode -1)

;; 关闭工具栏
(tool-bar-mode -1)

;; KDE Plasma(Wayland) 上 GTK/X11 版 Emacs 拖右下角无法缩放窗口
;; 推荐安装版本是 emacs-wayland
;; 改为按像素调整尺寸即可恢复, 在最初 frame 创建前设置
(setq frame-resize-pixelwise t)

;; 字体: Maple Mono NF CN(混排等宽, 圆角, 内置 Nerd Font 图标)
;;   CJK 字形严格 = 2 倍拉丁字宽 => org 表格/终端的中英混排对齐(字体官方保证);
;;   NF = 内置 Nerd Font 图标, 将来 treemacs-nerd-icons 不用再装图标字体.
;;   整套用它, 不要再给 han 单独设字体, 否则宽度比例又会错位.
;; (130 = 13pt, 想改字号就调这里; 装字体见同目录的 initmint.sh)
(set-face-attribute 'default nil :family "Maple Mono NF CN" :height 130)

(provide 'early-init)
;;; early-init.el ends here
