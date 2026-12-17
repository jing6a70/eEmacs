;;; use-eat.el --- 终端模拟器 Eat -*- lexical-binding: t; -*-
;; /modules/tools/use-eat.el
;; 在 Emacs 里运行 opencode 这类全屏 TUI 程序.
;;
;; 注意: `M-x shell' / `C-x p s' / eshell 是行模式 shell, 不是终端模拟器,
;; 它们会把 opencode 的光标定位/清屏等控制序列显示成乱码. 跑 TUI 请用 Eat.
;;
;; 入口: 工程内按 `C-x p t' (eat-project), 在工程根目录打开终端;
;; 也可以直接 `M-x eat'. TERM 由 eat-term-name 按显示能力自动设置
;; (eat-truecolor / eat-256color ...), 不要手动设成 dumb.

(use-package eat
  :ensure t
  :commands (eat eat-project eat-project-other-window))

(with-eval-after-load 'project
  (keymap-set project-prefix-map "t" #'eat-project))

(provide 'use-eat)
;;; use-eat.el ends here
