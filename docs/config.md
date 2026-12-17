# 配置说明

本配置以 Emacs 内置功能为主，另用 `use-package` 引入第三方包，按用途分：

- 编辑：`magit`、`diff-hl`、`undo-tree`、`hungry-delete`、`iedit`
- 界面：`dashboard`、`treemacs`
- 补全：`vertico`、`orderless`、`marginalia`、`consult`、`embark`、`embark-consult`、`corfu`、`cape`
- 片段：`yasnippet`、`yasnippet-snippets`、`yasnippet-capf`
- 调试：`dape`
- LSP：`Eglot`（GNU ELPA 的 1.26，见 [eglot.md](eglot.md) 文首的版本说明）；`which-key` 只负责给 `C-c L` / `C-c l` 前缀加提示

（`magit-section` / `transient` / `with-editor` 等依赖随 magit 自动安装。）

当前已在 **GNU Emacs 31.1** 上验证。最低建议 Emacs 29：`theme-modus`、`pixel-scroll-precision-mode` 都依赖 29+。

## 目录结构

```text
~/.emacs.d/
├── early-init.el            # 最早执行: 关闭 UI、字体、启动期 GC 调优
├── init.el                  # 入口: 目录设定、按清单加载 modules、启动 server
├── initmint.sh              # 新机器初始化: 安装/校验 Maple Mono NF CN 字体
├── modules/                  # 功能模块, 分类分目录; 启用清单见 init.el 的 eeq/module-manifest
│   ├── config/               # elpa / view / edit / suppress / compat / theme-<名> / keybindings —— 内置调优, 主题任选其一, 个人键位收尾
│   ├── completion/           # vertico / corfu / yasnippet
│   ├── editor/               # undo-tree / hungry-delete / multi-edit
│   ├── display/            # dashboard / treemacs
│   ├── tools/                # magit/（目录式） / dape / eat
│   └── lang/                 # lsp(LSP 通用) / cc(clangd + 头/源切换)
└── docs/                    # 文档(config.md / project.md / debug.md / multi-edit.md / undo-tree.md / corfu.md / yasnippet.md / eglot.md / quickstartguide.org)
```

## 启动流程

```text
early-init.el
  └─ init.el
       ├─ .config-auto.el          (存在则加载, 不存在静默跳过)
       ├─ modules/  (eeq/module-manifest 依次加载, 分类有序)
       │   ├─ config/      elpa → view → edit → suppress → compat → theme-<名> → keybindings
       │   ├─ completion/  vertico → corfu → yasnippet
       │   ├─ editor/     undo-tree → hungry-delete → multi-edit
       │   ├─ display/     dashboard → treemacs
       │   ├─ tools/      magit/ → dape → eat
       │   └─ lang/       lsp → cc
       └─ server-start / emacs-startup-hook
```

全部配置都是数据驱动加载：见 `init.el` 的 `eeq/module-manifest`。
config 分类承担原 core/ 的职责（内置功能调优 + 主题），必须排最前：elpa 注册包源，其余模块的 `:ensure t` 依赖它。
新增模块 = 文件放进 `modules/<分类>/` + 清单登记一项，无需改加载逻辑。

## early-init.el（最早执行）

| 内容 | 说明 |
|---|---|
| `gc-cons-threshold` → `most-positive-fixnum` | 启动阶段几乎不触发 GC，缩短启动时间；启动完成后恢复为 16MB |
| `menu-bar-mode` / `tool-bar-mode` / `scroll-bar-mode` 关闭 | 在首个 frame 创建前生效，避免启动时界面闪烁 |
| 字体 | `set-face-attribute 'default` 指定混排等宽 `Maple Mono NF CN` 13pt（`130`）：CJK 严格 2× 拉丁宽，org 表格/终端中英混排对齐；NF 内置 Nerd Font 图标。整套用它，不再给 han 单独设字体。安装用 `./initmint.sh`（Arch 走 AUR `maplemono-nf-cn-unhinted`，否则从 release 下载解出基础字重到 `~/.local/share/fonts`） |

## init.el（入口）

| 内容 | 说明 |
|---|---|
| `user-emacs-directory` | 取 `init.el` 实际所在目录（`file-truename`），配置目录可整体搬到任意位置 |
| `custom-file` → `.config-auto.el` | `M-x customize-*` 的写入定向到独立文件（已 gitignore），不污染 `init.el`；存在则 `load ... 'noerror` |
| 加载顺序 | `eeq/module-manifest` 依次加载（分类有序），见上方流程图 |
| `eeq/module-manifest` | 按分类列出模块（config / completion / editor / ui / tools / lang），对应 `modules/<分类>/<模块>/config.el`，类间与类内均按序加载；config 必须排最前（elpa 注册包源，其余模块的 `:ensure t` 依赖它）。**主题切换 = 交换 init.el 清单里的注释**（全部主题都列着，生效的一个不注释）。清单登记但文件缺失 → 启动报错（手误立即暴露）；模块内部 eval 失败 → `display-warning` 警告并继续（`require ... 'noerror` 挡不住这种错误，必须用 `condition-case`） |
| `server-start` | `noninteractive` / `daemonp` / 已有 server 时跳过，其余情况启动 Emacs server |
| `emacs-startup-hook` | 启动完成后把 `gc-cons-threshold` 恢复为 16MB |

## modules/config/elpa/config.el（包管理）

| 内容 | 说明 |
|---|---|
| 包源 | GNU ELPA（`https://elpa.gnu.org/packages/`）+ MELPA（`https://melpa.org/packages/`），追加到 `package-archives` 末尾 |
| `package-initialize` | 仅在 Emacs < 29 时显式调用；29+ 依赖启动时默认的包激活 |
| `package-activate-all` | 仅 noninteractive（`emacs --batch` / 脚本调用）时显式调用——29+ 的自动包激活不覆盖批量场景；不补这行，batch 冒烟测试会满屏 `Cannot load xxx` |
| 自动安装 | 各模块的 `use-package ... :ensure t`：包缺失时从上述源安装到 `elpa/` |

## modules/config/view/config.el（界面与显示）

| 选项 | 说明 |
|---|---|
| `menu-bar-mode` / `tool-bar-mode` / `scroll-bar-mode` 关闭 | 极简界面 |
| `inhibit-splash-screen t`、`initial-scratch-message nil` | 跳过启动画面，`*scratch*` 留空 |
| `ring-bell-function 'ignore` | 关闭响铃 |
| `cursor-type 'bar`、`cursor-in-non-selected-windows nil`、`blink-cursor-mode -1` | 竖线光标、非活动窗口不显示光标、不闪烁 |
| `scroll-conservatively 101`、`scroll-margin 2` | 光标接近边缘时提前滚动，边缘保留 2 行 |
| `column-number-mode`、`which-function-mode` | mode-line 显示 `行号:列号` 和当前函数名 |
| `winner-mode`、`windmove-default-keybindings` | `C-c <left>` / `C-c <right>` 撤销/重做窗口布局；`Shift + 方向键` 切换窗口 |
| `use-dialog-box nil` | 禁用 GUI 弹窗，交互走 minibuffer |
| `global-auto-revert-mode` | 文件被外部修改后自动重载；`auto-revert-avoid-polling t`、`auto-revert-verbose t` |
| `global-display-line-numbers-mode` | 全局行号（Emacs 26.1+） |
| `read-extended-command-predicate` | `M-x` 不列内部命令（Emacs 28.1+）；补全界面本身交给 `modules/completion/vertico/config.el`，这里不再开 fido |
| `pixel-scroll-precision-mode` | 像素级平滑滚动（Emacs 29.1+） |

## modules/config/edit/config.el（编辑行为）

| 选项 | 说明 |
|---|---|
| `make-backup-files nil` | 不生成 `file~` 备份 |
| `require-final-newline t` | 保存时保证文件以换行结尾 |
| `prefer-coding-system 'utf-8` | 统一 UTF-8 |
| `delete-by-moving-to-trash t` | 删除文件移入系统回收站 |
| `electric-pair-mode`、`show-paren-mode` | 自动补配对括号、高亮匹配括号 |
| `delete-selection-mode` | 选中后直接输入即覆盖 |
| `recentf-mode`、`save-place-mode`、`savehist-mode` | 最近文件、恢复光标位置、持久化 minibuffer / `M-x` 历史 |
| 撤销容量 | 不在此设置：undo-tree-mode 用 `undo-tree-limit`（默认 80M 等）覆盖 buffer 的 `undo-limit`，本文件设了也不起作用；调容量去 modules/editor/undo-tree |
| `dired-dwim-target t` | 两个 dired 窗口之间直接复制/移动 |
| `repeat-mode` | 重复命令免前缀键（Emacs 28.1+） |
| `c-default-style "linux"`、`indent-tabs-mode nil`、`tab-width 4`、`c-basic-offset 4` | C/C++ 采用 Linux 内核风格，缩进 4 个空格 |

## modules/config/theme-dracula/config.el（主题）

| 可选模块 | 主题 | 来源 |
|---|---|---|
| `theme-dracula` | doom-dracula | doom-themes 包（MELPA） |
| `theme-doom-one` | doom-one（暗色变体） | doom-themes 包（MELPA） |
| `theme-modus` | modus-vivendi-tinted | Emacs 29+ 内置 |
| `theme-tsdh` | tsdh-dark | 任何 Emacs，零包依赖 |

全部主题都列在 init.el 清单里，生效的那个不注释、其余 `;;` 注释掉；换主题 = 交换注释。

没有回退链：主题包缺失时该模块启动警告，不静默换别的主题。

**别用 `M-x customize-themes` 切主题**：它会写 `.config-auto.el` 的 `custom-enabled-themes`，和清单选中项打架。

## modules/config/suppress/config.el（告警收敛）

前两项仅对 Emacs 28.1+ 生效，最后一项仅对 Emacs < 30 生效：

| 选项 | 说明 |
|---|---|
| `byte-compile-docstring-max-column 120` | docstring 超过 120 列才告警（默认 80） |
| `byte-compile-warnings '(not not-unused lexical)` | 关闭 `_` 前缀变量的 `not-unused` 告警与宏展开产生的 `lexical` 误报，其余保持默认 |
| `native-comp-jit-compilation-deny-list` | Emacs < 30 时把 `/project\.el\'` 加进跳过列表：project 0.12.0（eglot 1.26 的依赖）引用了 Emacs 30 才有的 `Buffer-menu-show-internal`、`customize-dirlocals`，JIT native 编译会刷两条 `Warning (comp)`；包内有 `.elc`，跳过 native 编译只退化为字节码，功能不变。运行期缺变量由 `modules/config/compat/config.el` 补 |

## modules/config/compat/config.el（跨版本补丁）

第三方包比内置库新时需要的补丁，只有两行，但要写清来由：

| 补丁 | 说明 |
|---|---|
| `Buffer-menu-show-internal` | project 0.12.0（`eglot 1.26` 的依赖）在 Emacs 29 上会读这个 Emacs 30 才有的变量，导致 `C-x p b`（`project-list-buffers`）报 `void-variable`；`compat.el` 在 `emacs-version < 30` 时给个 `nil` 缺省值，30+ 用真身不覆盖 |

以后升级 Emacs 到 30+ 时这条补丁即可删除（它自带 `version<` 判断，留着也无害）。

注意它的 feature 是 `config-compat`，**不能** `(provide 'compat)`：ELPA 的 `compat` 包
（corfu/cape/vertico/consult/orderless/magit 都依赖）同名，提前 provide 会让它们的
`(require 'compat)` 短路，真正的 compat 库不加载。

## modules/tools/magit/config.el（magit + diff-hl）

| 内容 | 说明 |
|---|---|
| `use-package magit :ensure t` | 延迟加载，首次按 `C-x g` / `C-x M-g` 时触发 autoload |
| `magit-display-buffer-function` / `magit-bury-buffer-function` | status 全屏显示，退出时恢复原窗口布局 |
| `magit-diff-refine-hunk 'all` | diff 行内精修 |
| `magit-save-repository-buffers 'dontask` | 刷新前保存仓库内缓冲区，不询问 |
| `magit-revision-show-gravatars t` | 提交记录显示头像 |
| `git-commit-summary-max-length 50`、`git-commit-fill-column 72` | 提交信息摘要 50 列、正文 72 列折行 |
| `magit-refresh-status-buffer nil` | 刷新时不重建 status 缓冲区 |
| `diff-hl` | 全局 `global-diff-hl-mode` + `diff-hl-flydiff-mode`，`diff-hl-show-staged-changes t`；终端环境（`display-graphic-p` 为 nil）改用右侧边栏 + `diff-hl-margin-mode` |

magit 的日常用法（暂存、提交、rebase、log 等）见 [../modules/tools/magit/README.zh.org](../modules/tools/magit/README.zh.org)。

## modules/tools/dape/config.el（调试）

| 内容 | 说明 |
|---|---|
| `dape-configs` 中 `gdb` | 追加 `defer-launch-attach t`，启动/附加延后到真正需要时 |
| `dape-buffer-window-arrangement 'right` | 调试面板显示在右侧 |
| `gdb-remote` 配置 | `gdb-multiarch --interpreter=dap`，`:request "attach"`，`:target "host:port"` |
| `eeq/dape-remote` | 交互式选择本地程序、目标主机（默认 `172.16.1.101`）、端口（默认 `1234`），组装成 `gdb-remote` 配置后调用 `dape` |
| `C-c d` 前缀键 | 见下表 |

`C-c d` 下绑定的调试键：

| 键 | 功能 | 键 | 功能 |
|---|---|---|---|
| `d` | `dape`（本地启动） | `a` | `eeq/dape-remote`（远程 attach） |
| `c` | continue | `n` | next |
| `s` | step in | `f` | step out |
| `u` | until | `r` | restart |
| `P` | pause | `b` | 断点开关 |
| `e` | 条件断点 | `l` | log 断点 |
| `p` | 求值表达式 | `w` | watch（DWIM） |
| `i` | info | `x` | memory |
| `q` | quit | `k` | kill |
| `R` | repl | | |
| `<` | 栈帧上移 | `>` | 栈帧下移 |

注意：`eeq/dape-remote` 用 `read-file-name ... mustmatch=t` 选本地程序，**必须选已存在的文件**，不支持手输不存在的路径。

调试用法（gdbserver、Qt Creator、断点、内存查看等）见 [debug.md](debug.md)。

## modules/display/dashboard/config.el（启动欢迎页）

| 内容 | 说明 |
|---|---|
| `use-package dashboard :ensure t` | 从 MELPA 安装，启动时显示欢迎页 |
| `dashboard-items` | 最近工程 10 / 最近文件 5 / 书签 3 |
| `dashboard-projects-backend 'project-el` | 工程列表复用 project.el 的 `project-list-file`（Emacs ≤30 是 `~/.emacs.d/projects`，31 起改名 `projects.eld`；它由 project.el 自动生成、内容是本机绝对路径，**已 gitignore，按机器各自维护**），与 `C-x p p`、treemacs 的 `C-c t` / `C-c T` 共用同一份历史；也可 `M-x project-remember-projects-under` 批量登记 |
| `dashboard-startup-banner 'logo`、`dashboard-center-content t` | 显示 Emacs logo，内容居中 |
| `dashboard-setup-startup-hook` | 仅在**不带文件参数**启动时生效（`emacs foo.c` 不会显示欢迎页） |

工程区块要显示内容，需先让工程进入历史：在工程里执行 `M-x project-remember-project`，
或 `M-x project-remember-projects-under RET ~/Desktop RET`。欢迎页里按 `p` 跳到工程区块、`r` 跳到最近文件区块。

## modules/display/treemacs/config.el（左侧文件树）

| 内容 | 说明 |
|---|---|
| `C-c t` | 开关侧栏；当前工程不在 workspace 里时，先登记进 project.el 再加进树并定位过去（`eeq/treemacs-toggle`，走 project.el 的 `.git` 根，不弹目录选择） |
| `C-c T` | `eeq/treemacs-add-current-project`：先把当前工程登记进 project.el，再 `treemacs-add-and-display-current-project`（projectile → project.el → 当前目录） |
| 延迟加载 | `use-package ... :bind`，首次按键才真正加载 treemacs |
| `treemacs-width 32` | 侧栏宽度 32 列 |
| `treemacs-follow-mode` | 光标移动时在树中定位当前文件 |
| `treemacs-filewatch-mode` | 文件系统变动后自动刷新 |
| `treemacs-git-mode 'deferred` | git 状态着色；deferred 变体需要 `python3` |
| 首次打开 | 只有直接 `M-x treemacs`（空 workspace）才会弹 `Project root:`，默认值是当前目录；`C-c t` / `C-c T` 走的是「先取 project.el 工程根再加树」，不会遇到这个提示，因此**不再**对 `treemacs--read-first-project-path` 做 advice |
| 工程清单 | **以 project.el 为唯一来源**，treemacs 只做展示：`treemacs-persist-file` 设为 `nil` 关闭自带持久化；打开侧栏时 `treemacs-post-buffer-init-hook` 把 `project-known-project-roots` 里还没有的工程补进 workspace；dashboard 的 Projects 块读的也是这份列表 |

图标默认为内置简易图标；想要 VS Code 那种文件类型图标，可安装 `treemacs-nerd-icons` 并执行
`(treemacs-load-theme "nerd-icons")`，前提是系统已安装 Nerd Font。

工程管理与侧栏的完整操作见 [project.md](project.md)。

## modules/editor/undo-tree/config.el（撤销树）

| 内容 | 说明 |
|---|---|
| `use-package undo-tree :ensure t` | 从 MELPA 安装；把线性的 undo 历史组织成树，撤销后继续编辑不会丢掉被撤销的分支 |
| `:init (global-undo-tree-mode 1)` | `global-undo-tree-mode` 是 autoload 的**全局** minor mode；use-package 在没有 `:defer` / `:bind` 时启动即 `require`，写 `:config` 同样会执行，放 `:init` 只是让它更早接管、不依赖加载时机 |
| `undo-tree-auto-save-history` → `nil` | 该变量**默认为 `t`**，会在每个保存过的文件旁生成 `.文件名.~undo-tree~`；置 nil 后撤销历史只存在于当前会话 |
| 撤销容量 | `undo-tree-mode` 会按 `undo-tree-limit` / `undo-tree-strong-limit` / `undo-tree-outer-limit`（默认 80M / 120M / 360M）覆盖当前 buffer 的 `undo-limit` 等，因此 `modules/config/edit/config.el` 里不设 undo-limit（设了也不起作用） |
| 模式行 | lighter 默认为 ` Undo-Tree`，想缩短可加 `(setq undo-tree-mode-lighter " UT")` |

`C-/`（undo）、`M-_`（redo）、`C-x u`（可视化界面，在分支间切换）由 undo-tree 接管。
想跨会话保存撤销历史，把 `undo-tree-auto-save-history` 设回 `t`，并给 `.gitignore` 补 `.*.~undo-tree~`（或用 `undo-tree-history-directory-alist` 集中存放）。
可视化界面的按键、`q` 与 `C-q` 的区别、容量设置的完整说明见 [undo-tree.md](undo-tree.md)。

## modules/editor/hungry-delete/config.el（连删空白）

| 内容 | 说明 |
|---|---|
| `use-package hungry-delete :ensure t` | 从 MELPA 安装；把 cc-mode 的 hungry delete 抽成通用 minor mode |
| `:config (global-hungry-delete-mode 1)` | 全局开启。因为没写 `:defer` / `:bind`，use-package 启动即 `require`，`:config` 必然执行；一旦以后加了 `:defer`，这句得挪到 `:init` |
| 删除行为 | 光标前/后有连续空白（`hungry-delete-chars-to-skip`，默认空格、Tab、换行、回车、换页）时一次删掉整段，否则退化为删一个字符 |
| 与选区 | 有选区时优先删/杀选区，与 `modules/config/edit/config.el` 的 `delete-selection-mode` 兼容；矩形标记时走原生删除 |
| 跳过的 mode | `hungry-delete-except-modes` 默认 `help-mode` / `calc-mode` / `minibuffer-inactive-mode` |
| 词间空白 | `hungry-delete-join-reluctantly` 设为 `t` 后，删掉两词之间的空白会保留一个空格，避免把 `foo bar` 粘成 `foobar` |
| 模式行 | lighter 为 ` h`，几乎不占地方 |
| 兼容性 | 2021 年的版本，源码用了 27.1 起废弃的 `seq-contains`（只在 `hungry-delete-join-reluctantly` 非 nil 时执行），编译有警告但不影响默认配置 |

按键无需额外绑定：`DEL` / `C-d` 等通过 `[remap delete-backward-char]`、`[remap delete-forward-char]`、
`[remap delete-char]` 接管，`c-mode` 的 `c-electric-backspace` / `c-electric-delete-forward` 也在其中。

## modules/editor/multi-edit/config.el（批量多行编辑）

两类互补的批量编辑：`iedit` 管“同一个词到处改”，`occur-edit` 管“每行改的内容不一样”。

| 内容 | 说明 |
|---|---|
| `use-package iedit :ensure t` | 从 MELPA 安装；`iedit-toggle-key-default` 置 `nil` 关掉自带的自动绑定（它会把同一个键同时绑进 global / isearch / esc / help，`C-c .` 落在 `M-C-c`、`C-h C-c` 上会撞车），改由模块自己绑 |
| `C-c s`（`iedit-mode`） | 光标在符号上按一次，该符号所有出现处同步高亮，改一处全部跟着改；有选区时以选区内容为模式。再按一次退出 |
| `C-c s`（isearch 中） | 在 `C-M-s` / `C-r` 搜索后直接按 `C-c s`，以当前搜索串进入 iedit，可批量改正则匹配；也绕开了 `thing-at-point` 的词边界（`sh-mode` 这类 `.` 算符号的模式里，光标取词会连 `.x` 一起带上，本路径不受影响） |
| `M-C-c` / `C-h C-c` | 不绑定：`esc-map` 上 `M-C-c` 是 `exit-recursive-edit`、`help-map` 上 `C-h C-c` 是 `describe-copying`；重放上次改名用 `M-x iedit-execute-last-modification` |
| 键位选择 | `C-c s` 在 `c-mode` / `c++-mode` / `org-mode` / `sh-mode` / `emacs-lisp-mode` 里都未被占用（已实测），不需要再按 mode 覆盖 |
| `iedit-execute-last-modification` | 记住上一次的批量改名，可在另一个 buffer 里直接重放（适合跨文件改名） |
| `C-c e`（`eeq/occur-edit-symbol`） | 以光标处符号做 `occur`（`\_<…\_>` 词边界匹配），弹出 `*Occur*` 并直接进入 `occur-edit-mode`；等价于 `M-x occur` 后按 `e`，少一次窗口切换 |
| occur-edit 的写回语义 | Emacs 29 起是**实时联动**：在 `*Occur*` 里改一行，源 buffer 立刻同步；`C-c C-c`（`occur-cease-edit`）只是退出编辑态回到普通 `occur-mode`，再按 `e` 可回去继续 |
| 限制 | occur 条目不能新增（插入换行会被丢弃）；源 buffer 只读时只在回显区提示、不会修改；`occur` 复用同一个 `*Occur*` buffer |

两者都不依赖 overlay 堆叠，比 multiple-cursors 在 `flycheck` / `company` 场景下更稳。
列/矩形编辑仍走内置的 `C-x SPC` + `C-x r t`，按行套用同一操作走 `C-x C-k r`（`apply-macro-to-region-lines`），都不需要装包。
按键冲突提醒：`C-c .` 在 `c-mode` 里是 `c-set-style`、在 `org-mode` 里是 `org-time-stamp`，正因为这个才换成了 `C-c s`（实测各模式均空闲）。`C-;` 也早已释放。
完整的用法、范围控制与常见坑见 [multi-edit.md](multi-edit.md)。

## modules/completion/vertico/config.el（补全框架）

| 内容 | 说明 |
|---|---|
| `vertico` | 竖直候选列表，`vertico-count 13`、`vertico-cycle t`；`C-x` 前缀下用 `vertico-directory-*` 处理目录名（DEL 整段删目录、`M-DEL` 删一段词） |
| `orderless` | 匹配引擎：空格分隔、任意顺序，`"conf init"` 可匹配 `init-config.el`；文件类补全改用 `basic partial-completion`，因为路径上用 orderless 会乱 |
| `marginalia` | 候选右侧旁注：`M-x` 显示命令简介，文件名显示大小/权限 |
| `consult` | `C-x b` 缓冲/书签/最近文件、`C-s` 行内搜索、`M-s r` ripgrep、`M-y` kill-ring 预览、`M-g g/m/i` 行号/标记/imenu |
| `embark` | `C-.` 对当前候选执行动作（复制、删除、重命名、批量标记）；`C-;` 是 `embark-dwim` |
| `embark-consult` | 让 `embark-collect` 缓冲区支持 consult 的实时预览 |

两点说明：

- **不再启用 fido**：`modules/config/view/config.el` 里的 `fido-vertical-mode` 已移除，`fido`/`icomplete` 与 vertico 抢同一个 minibuffer，不能共存；`read-extended-command-predicate` 保留。
- **`C-s` 给了 `consult-line`**：更快的行内搜索；isearch 仍可用 `C-M-s`（正则）或 `C-r`（反向）进入，`docs/multi-edit.md` 里 `搜索 → C-c s 进 iedit` 的流程改从这两个键进。`M-.` 留给 `xref-find-definitions`，`embark-dwim` 放到了已释放的 `C-;`。

`vertico-directory` 是随 vertico 分发的扩展（不在 `vertico.el` 里、也没有 autoload），模块里显式 `(require 'vertico-directory)`，否则按 `DEL` 会报 `void-function`。

## modules/completion/corfu/config.el（行内补全）

| 内容 | 说明 |
|---|---|
| `corfu` | 缓冲区内补全弹窗；`corfu-auto t`、`corfu-auto-delay 0.25`、`corfu-auto-prefix 2`（默认 3；设 1 会在每个字符上都打一次 LSP 请求）、`corfu-cycle t`；`corfu-preselect` / `corfu-preview-current` 保持默认（`'valid` / `'insert`，改 `'prompt` + `nil` 会让 `RET` 只接受输入、像"补全失效"）；开 `corfu-popupinfo-mode`，文档延迟 `(0.6 . 0.4)`（调太短会频繁向 clangd 要 hover） |
| `orderless` | 只在 `vertico.el` 里配（`completion-styles`、`completion-category-overrides`），本模块不重复，避免两处维护 |
| `cape` | LSP 之外的后备候选：`cape-file`(80) 补路径、`cape-dabbrev`(90) 补词；按 CAPF 深度排在 LSP（0）之后 |
| `yasnippet-capf` | 片段候选（50）。**cape 没有 yasnippet 后端**，不要写 `cape-yasnippet` |
| 作用范围 | 以上后备只挂在 `prog-mode` / `text-mode` / `org-mode` 里 |
| TAB | 没有改 `tab-always-indent`：TAB 仍是缩进，弹窗靠 `corfu-auto` 自动弹出 |

完整说明见 [corfu.md](corfu.md)。

## modules/completion/yasnippet/config.el（代码片段）

| 内容 | 说明 |
|---|---|
| `C-c y` | `yas-insert-snippet`，用 vertico + orderless 按名字挑片段 |
| `yas-snippet-dirs` | 默认值本来就是 `~/.emacs.d/snippets/`，模块只负责把目录建出来，不重复追加 |
| `yasnippet-snippets` | 现成片段库（C/C++/Python/JS 等），加载时自动挂进 `yas-snippet-dirs` |
| `:demand t` | 必须写：`:bind` 会把包推迟到首次按键，那样 `yas-global-mode` 启动时根本不会执行 |
| `yas-global-mode` | 全局开启；没把 TAB 给 `yas-expand`，避免和缩进/corfu 抢键 |

片段目录结构、字段跳转键与自定义写法见 [yasnippet.md](yasnippet.md)。

## modules/lang/lsp/config.el（LSP 通用配置）

| 内容 | 说明 |
|---|---|
| `eglot` | 用 **GNU ELPA 的 1.26**（内置 1.15 与 dape 需要的 jsonrpc 1.0.30 不兼容，详见 [eglot.md](eglot.md)）；模块加载时检查 `package-installed-p 'eglot '(1 26)`，缺了自动 `package-install` 并提示重启；`:ensure nil` 不走 use-package 的安装，`:commands (eglot eglot-ensure)` 让语言文件调用时不立即加载 |
| 选项 | `eglot-autoshutdown t`（最后一个 buffer 关掉就收 server）、`eglot-send-changes-idle-time 0.5`、`eglot-extend-to-xref t`、`read-process-output-max` 1MB；通信日志用默认的 `eglot-events-buffer-config`（2MB）；server 主动改文件的确认交给 refactor 的 `refactor-confirmation`，**不要 setq** `eglot-confirm-server-*`（obsolete 别名，会出 defvaralias 告警） |
| `which-key` | Eglot 不依赖它，但 `C-c L` / `C-c l` 前缀按下去能列出后续按键，保留 |
| `C-c L` 前缀 | `r` 改名、`a` code action、`o` 整理 import、`f` 格式化、`h` `eldoc-doc-buffer`、`e` 通信日志、`s` 断开、`R` 重连；`g` 子前缀：`g` 定义 / `d` 声明 / `i` 实现 / `t` 类型定义 / `r` 引用 / `a` 工程搜符号（`xref-find-apropos`） |
| `C-c .` / `C-c ,` / `C-c f` | 跳定义 / 跳回 / 找引用的短键（`M-.` `M-,` `M-?` 同效）；`C-c .` 在 C/C++ 里覆盖 cc-mode 默认的 `c-set-style` |
| `C-c l` 前缀 | `s` `consult-imenu`（文件内符号）、`d` `consult-flymake`（诊断带预览）、`i` `eglot-inlay-hints-mode`、`r` 引用；`.` 头/源切换（`eeq/eglot-switch-header`，此键由 `modules/lang/cc/config.el` 挂入：优先 clangd 的 `switchSourceHeader`，没接管时按同名 + 换扩展名在当前目录/工程内找）。C/C++/ObjC buffer 里同一命令还绑在 **`F4`**（改 `c-mode-map` 等 C 系 mode map，不污染全局） |
| `M-9` | `flymake-show-project-diagnostics`，按文件分组的工程级错误列表 |
| 接管 buffer 后自动开启 | flymake（诊断）、eldoc（签名/悬停）、`completion-at-point-functions`（corfu 的 LSP 候选）、xref 后端、imenu、inlay hints、`eglot-semantic-tokens-mode`——都是 Eglot 自己做的，模块里不用重复配 |
| 语言文件共用 | `eeq/add-exec-path`（往 `exec-path`/$PATH 前插用户 bin 目录）、`eeq/eglot-ensure-with-server`（server 不在 PATH 时只报警告，不阻断） |

各语言的 mode hook 与 server 参数不放在这里，由语言文件（如 `modules/lang/cc/config.el`）调用 `eeq/eglot-ensure-with-server`。
完整说明见 [eglot.md](eglot.md)。

## modules/lang/cc/config.el（C/C++：clangd + 头/源切换）

| 内容 | 说明 |
|---|---|
| 启动时机 | `c-mode-hook` / `c++-mode-hook` / `objc-mode-hook` 里调 `eeq/eglot-ensure-with-server`，clangd 存在才 `eglot-ensure` |
| 头/源切换 | `F4` / `C-c l .`（`eeq/eglot-switch-header`，随 LSP 通用层迁出的 C/C++ 部分归入本模块）：优先 clangd `switchSourceHeader`，兜底按同名 + 换扩展名在当前目录 / 工程内搜索 |
| server 映射 | 显式注册 `(c-mode c-ts-mode c++-mode c++-ts-mode objc-mode) → ("clangd" "--background-index")`，保留 `ccls` 作备选；`--background-index` 让 clangd 按 `compile_commands.json` 建**全工程**后台索引，跳转/引用/F4 不需要先打开目标文件（补全仍是 per-buffer） |
| 签名提示 | 由 Eglot 的 eldoc 集成负责：输入 `(` `,` 时在 **echo area** 显示；`corfu` 弹窗里只显示候选与文档摘要，不显示调用签名 |
| clangd 缺失 | 只在 `*Warnings*` 里留一条记录，不阻断打开文件 |
| 工程根与参数 | 工程根由 Eglot/project.el 推断（`.git`、`compile_commands.json` 等）；clangd 自己的参数优先写在工程根的 `.clangd` 里 |

## modules/config/keybindings/config.el（个人快捷键）

| 按键 | 功能 |
|---|---|
| `F2` | 打开 `init.el` |
| `C-x C-b` | `ibuffer`（替代默认 `buffer-menu`） |

## 版本相关行为

| 版本门槛 | 受影响项 |
|---|---|
| Emacs < 29 | `modules/config/elpa/config.el` 显式 `package-initialize`；theme-modus 不可用（需 29+ 内置） |
| Emacs ≥ 29 | 依赖默认包激活；主题见 config 分类下的 theme-<名> 模块 |
| Emacs 28.1+ | `read-extended-command-predicate`、`repeat-mode`、`modules/config/suppress/config.el` 整体生效 |
| Emacs 26.1+ | `global-display-line-numbers-mode` |
| Emacs 29.1+ | `pixel-scroll-precision-mode`；Eglot 走 GNU ELPA 的 1.26（内置的 1.15 与 dape 需要的 jsonrpc 1.0.30 不兼容），见 [eglot.md](eglot.md) |

版本判断使用 `version<=` / `emacs-major-version`，低版本自动跳过对应功能，不会报错。

## 常用按键速查

| 按键 | 功能 |
|---|---|
| `F2` | 打开 `init.el` |
| `C-x C-b` | `ibuffer` 缓冲区列表 |
| `C-x g` / `C-x M-g` | magit-status / magit-dispatch |
| `C-c d` | dape 调试前缀键（见上文） |
| `C-c L` | Eglot 操作前缀（改名/code action/格式化/跳转，见 [eglot.md](eglot.md)） |
| `C-c l` | Eglot 查看前缀（符号/诊断/inlay hints/头文件切换，见 [eglot.md](eglot.md)） |
| `M-9` | 工程级诊断列表（flymake） |
| `C-c .` / `C-c ,` / `C-c f` | 跳到定义 / 跳回 / 找引用（xref；同 `M-.` `M-,` `M-?`） |
| `C-c L g a` | 工程内按名字搜符号（`xref-find-apropos`，Eglot 的 `workspace/symbol`） |
| `C-x u`（可连按 `u`） | 撤销（repeat-mode） |
| `C-c <left>` / `C-c <right>` | 撤销 / 重做窗口布局 |
| `Shift + ↑↓←→` | 切换窗口焦点 |
| `F4` | C/C++ 源文件 ↔ 头文件（仅 C/C++/ObjC buffer；见 [eglot.md](eglot.md)） |

## 恢复默认行为

所有选项按文件、逐条独立。不想要某项功能，注释掉对应行重启 Emacs 即可。
`M-x customize-*` 写入的 `.config-auto.el` 已被 gitignore，可随时删除让它重新生成。
