# Apex Emacs 功能概览

> 全部功能 = 13 个模块(五类分工) + core 全局体验.
> 模块细节见 `modules/<分类>/<模块>/README.zh.org`; 架构与加载器见 [docs/config.md](docs/config.md).

## completion/ 补全双栈

| 插件 | 功能 | 入口 |
|---|---|---|
| **vertico** | minibuffer 竖直候选列表: 一切 `completing-read` 场景(M-x、C-x b、找文件)的统一 UI | 随处生效 |
| **orderless** | 匹配引擎: 空格分词、任意顺序, `conf init` 能匹配 `init-config.el` | 自动生效 |
| **marginalia** | 候选右侧旁注: M-x 显示命令简介, 文件显示大小/权限, buffer 显示模式 | 自动生效 |
| **consult** | 搜索与导航全家桶: 行内搜索、工程 ripgrep 搜索、跳行号/符号、kill-ring 预览 | `C-s` 行内搜, `M-s r` 工程搜, `C-x b`(含书签/最近文件), `M-y` |
| **embark** | 对"当前目标"执行上下文动作: 候选上直接复制/删除/重命名/导出 | `C-.` 动作菜单, `C-;` 默认动作 |
| **corfu** | **缓冲区内**补全弹窗(与 vertico 分管两个层面): 停手 0.25 秒自动弹, LSP 候选优先 | 自动弹窗, TAB 补前缀 |
| **cape** | LSP 之外的后备候选: 文件路径、本 buffer 的词 | 混在同一弹窗 |
| **yasnippet** + 片段库 | 模板系统: 缩写展开成带跳转字段的代码骨架 | `C-c y` 按名选片段, 候选也进 corfu 弹窗 |

## editor/ 编辑增强

| 插件 | 功能 | 入口 |
|---|---|---|
| **undo-tree** | 撤销历史从"一条线"变"一棵树": 撤销后再编辑不丢旧分支, 可视化界面里切分支 | `C-/` 撤, `M-_` 重做, `C-x u` 树视图 |
| **hungry-delete** | `DEL` 一次删光连续空白, 不再一格一格抠 | `DEL` / `C-d` |
| **iedit + occur-edit** | 批量编辑双入口: 同一个词到处改 vs 匹配行逐行各改各的 | `C-c s` 同步改名, `C-c e` 逐行改 |

## ui/ 界面

| 插件 | 功能 | 入口 |
|---|---|---|
| **dashboard** | 启动欢迎页: 最近 10 个工程 + 最近文件 + 书签, 工程清单与 project.el 同源 | 无文件参数启动时 |
| **treemacs** | 左侧文件树: git 状态着色、光标跟随定位、文件变动自动刷新 | `C-c t` 开关, `C-c T` 加当前工程 |

## tools/ 工具

| 插件 | 功能 | 入口 |
|---|---|---|
| **magit** | 完整的 Git porcelain: status/暂存/提交/变基/推送全键盘流, 词级 diff 精化 | `C-x g` status, `C-x M-g` 总面板 |
| **diff-hl** | 每个文件的 fringe 上实时标出未提交的增/删/改行(magit 操作后同步) | 自动生效 |
| **dape** | DAP 调试器: 断点/单步/监视/内存查看, 支持 gdbserver 远程附加 | `C-c d` 前缀(`d` 本地启动, `a` 远程附加) |
| **eat** | 真·终端模拟器(纯 Elisp, 比 Term 快 3 倍), 跑 opencode 这类全屏 TUI | `C-x p t` 工程根开终端 |

## lang/ 语言智能

| 插件 | 功能 | 入口 |
|---|---|---|
| **eglot**(1.26) | LSP 客户端: 接管 buffer 即得诊断(flymake)、补全、悬停签名、xref 跳转、imenu、inlay hints | C/C++ 打开自动起 clangd(全工程后台索引) |
| **which-key** | 按前缀键后底部列出后续键位, 不用背 | 按任意前缀即见 |

LSP 键位: `C-c L` 操作(改名 r / code action a / 格式化 f / 重连 R), `C-c l` 查看(符号 s / 诊断 d / inlay i),
`C-c .` 跳定义, `C-c f` 找引用, `M-9` 工程级错误列表, **F4 头/源文件互切**.

## 核心体验(modules/config, 内置功能)

- **窗口**: `Shift+方向键` 切窗口; `C-c ←/→` 撤销/重做窗口布局(winner-mode)
- **编辑**: 括号自动配对、选中即覆盖、保存自动加末换行、UTF-8
- **持久化**: 最近文件、光标位置、minibuffer 历史跨会话保留
- **显示**: 行号、当前函数名、像素级平滑滚动、文件外部修改自动重载
- **杂项**: `F2` 打开 init.el, `C-x C-b` ibuffer, Emacs server(emacsclient 秒开)

## 四条协作链路

1. **补全链**: minibuffer 走 vertico+orderless+embark; buffer 内走 corfu(LSP → 片段 → 路径 → 词 四层)
2. **LSP 链**: eglot 接管 → clangd 全工程索引 → 跳转/诊断/补全/F4 全通
3. **Git 链**: diff-hl 随时可见 → magit 一键流转 → 提交按 [docs/gcommit.org](docs/gcommit.org) 规范
4. **工程链**: project.el 唯一清单 → dashboard 速达、treemacs 展示、`C-x p p/t` 切换

## 外部依赖与字体

用到才装: `ripgrep`(工程搜索), `clangd`(C/C++ LSP), `gdb`/`gdb-multiarch`(调试), `python3`(treemacs git 着色).
字体 Maple Mono NF CN: 中英 2:1 混排对齐 + 内置 Nerd 图标(安装见 `./initmint.sh`).
