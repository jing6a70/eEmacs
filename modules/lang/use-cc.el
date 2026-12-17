;;; use-cc.el --- C/C++: clangd LSP(Eglot) + 头/源切换 -*- lexical-binding: t; -*-
;; /modules/lang/use-cc.el
;; 只负责 C/C++/ObjC: clangd 的启动与参数、头/源文件切换.
;; 通用 LSP 配置(eglot 版本、C-c L / C-c l 键位、ensure 工具函数)都在
;; use-lsp.el; 以后加其他语言就再建 use-python.el / use-go.el 等.
;; 键位: F4 头/源切换 | C-c l . 头/源切换 | C-c . 跳定义(cc-mode 内, 让位 c-set-style)
;; clangd 不在 PATH 时只在 *Warnings* 里提示, 不阻断打开文件.

;; 依赖通用层(manifest 里 lsp 排在 cc 之前, 这里显式声明依赖)
(require 'use-lsp)

(defun my/clangd-start ()
  "Start Eglot with clangd for the current C/C++ buffer if it is installed."
  (my/eglot-ensure-with-server "clangd" "安装: sudo apt install clangd"))

(add-hook 'c-mode-hook #'my/clangd-start)
(add-hook 'c++-mode-hook #'my/clangd-start)
(add-hook 'objc-mode-hook #'my/clangd-start)

;; 显式打开 clangd 的后台索引: 打开项目里的一个文件后, clangd 会用
;; compile_commands.json 建全工程索引(默认写到 ~/.cache/clangd/index),
;; 这样 F4 头/源切换、M-.、C-c f 引用在目标文件没打开时也能工作.
;; 用 eglot-alternatives 保留 ccls 作为 clangd 不存在时的备选.
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               (cons '(c-mode c-ts-mode c++-mode c++-ts-mode objc-mode)
                     (eglot-alternatives '(("clangd" "--background-index")
                                           "ccls")))))

;;; 头文件 <-> 源文件
;; 优先 clangd 的 switchSourceHeader: 它靠工程索引找对应文件, 目标文件不需要先打开.
;; 拿不到时再按"同名 + 换扩展名"在当前目录 / 整个工程里找, 不弹目录选择.
;; 下面的 declare-function 只是让字节编译安静, 本模块不 require eglot
;; (它由 Eglot 接管 buffer 时才真正加载).
(declare-function eglot-managed-p "eglot")
(declare-function eglot-current-server "eglot")
(declare-function eglot--TextDocumentIdentifier "eglot")
(declare-function eglot-uri-to-path "eglot" (uri))
(declare-function jsonrpc-request "jsonrpc" (server method params &rest args))

(defconst my/cc-source-extensions '("c" "cc" "cpp" "cxx" "m" "mm"))
(defconst my/cc-header-extensions '("h" "hh" "hpp" "hxx" "inl" "inc"))

(defun my/cc--counterpart-extensions (ext)
  "Return the source/header extensions matching EXT (or nil)."
  (cond ((member ext my/cc-source-extensions) my/cc-header-extensions)
        ((member ext my/cc-header-extensions) my/cc-source-extensions)))

(defun my/cc--find-counterpart ()
  "Find the same-named header/source of the current buffer, or nil.
Searches the current directory first, then the whole project."
  (let* ((file (buffer-file-name))
         (ext (and file (downcase (or (file-name-extension file) ""))))
         (stem (and file (file-name-sans-extension
                          (file-name-nondirectory file))))
         (exts (and file (my/cc--counterpart-extensions ext)))
         (dir (and file (file-name-directory file)))
         found)
    (when (and file exts)
      ;; 1) 同目录
      (dolist (e exts)
        (when (null found)
          (let ((f (expand-file-name (concat stem "." e) dir)))
            (when (file-exists-p f) (setq found f)))))
      ;; 2) 工程内任意目录的同名文件
      (when (null found)
        (let* ((project (ignore-errors (project-current)))
               (files (and project (ignore-errors (project-files project)))))
          (dolist (f files)
            (when (null found)
              (when (and (string= stem (file-name-sans-extension
                                        (file-name-nondirectory f)))
                         (member (downcase (or (file-name-extension f) ""))
                                 exts))
                (setq found f))))))
      found)))

(defun my/eglot-switch-header ()
  "Switch between the C/C++ header and its source file.
Uses clangd's switchSourceHeader when Eglot manages the buffer; otherwise
looks for a same-named file with the counterpart extension in the current
directory or anywhere in the project."
  (interactive)
  (let ((path (when (eglot-managed-p)
                (ignore-errors
                  ;; clangd 的扩展方法参数就是 TextDocumentIdentifier 本身,
                  ;; 不像标准方法那样再包一层 :textDocument
                  (jsonrpc-request (eglot-current-server)
                                   :textDocument/switchSourceHeader
                                   (eglot--TextDocumentIdentifier))))))
    ;; clangd 正常回绝对路径, 万一回 file:// URI 也认
    (when (and (stringp path) (string-prefix-p "file://" path))
      (setq path (eglot-uri-to-path path)))
    (if (and (stringp path) (not (string-empty-p path)))
        (find-file path)
      (let ((other (my/cc--find-counterpart)))
        (if other
            (find-file other)
          (user-error "No matching header/source for %s"
                      (or (buffer-file-name) (buffer-name))))))))

;;; 键位(C 系专属, 只改 C 系 mode map, 不污染全局):
;;   F4     源文件 <-> 头文件
;;   C-c .  跳到定义; cc-mode 默认把 C-c . 绑给 c-set-style, 这里让位
(with-eval-after-load 'cc-mode
  (dolist (map '(c-mode-map c++-mode-map objc-mode-map))
    (keymap-set (symbol-value map) "<f4>" #'my/eglot-switch-header)
    (keymap-set (symbol-value map) "C-c ." #'xref-find-definitions)))

;; C-c l . 头/源切换: 前缀键位在 use-lsp.el 定义, 这个键由本模块挂入
(keymap-set my/eglot-view-keymap "." #'my/eglot-switch-header)

(provide 'use-cc)
;;; use-cc.el ends here
