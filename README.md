# Apex Emacs

```
;; ┌─┐┌─┐┬─┐┌─┐┌─┐  ┌─┐┬ ┬┌─┐┬  ┌─┐┌─┐
;; ├─┘├┤ ├┬┘├┤ ├┤   ├─┤│ │├─┤│  ├┤ └─┐
;; ┴  └─┘┴└─└  └─┘  ┴ ┴└─┘┴ ┴┴─┘└─┘└─┘
;;         A P E X   E M A C S
```

**清单驱动的模块化 Emacs 配置 —— 为 C/C++ 与 Linux 打造**

[![Emacs](docs/img/badge-emacs.svg)](https://www.gnu.org/software/emacs/)
[![Platform](docs/img/badge-platform.svg)](https://kde.org/plasma-desktop/)
[![modules](docs/img/badge-modules.svg)](docs/14_modues.org)
[![packages](docs/img/badge-packages.svg)](modules)
[![tests](docs/img/badge-tests.svg)](tests/cc-treemacs-test.el)
[![License](docs/img/badge-license.svg)](LICENSE)

---

## ✨ 为什么值得停下来看

**1. 一份清单就是整个配置。** 没有层层叠叠的 `require`，启用什么模块只看一个 `defconst`：

```elisp
(defconst eeq/module-manifest
  '((config      . (elpa view org edit suppress compat theme-dracula))
    (completion  . (vertico corfu yasnippet))
    (editor      . (undo-tree hungry-delete multi-edit))
    (display     . (dashboard treemacs ace-window))
    (tools       . (magit dape eat))
    (lang        . (eglot-lsp cmake cc))))
```

新模块 = 建目录 + 登记一行，名字不在清单里就根本不存在。

**2. 文件树即工程（CProject）。** 在 treemacs 里右键 C/C++ 工程的任意位置，`Projects` 组里多出一个 `CProject`，CLion 式的"建/删即编译单元"：

```
Projects ──► CProject
              ├── New C Module ──────── Foo.h + Foo.c 带骨架静默落盘
              ├── New C++ Class ────── Foo.h + Foo.cpp + class/ctor/dtor 模板
              ├── Delete C Module: Foo.h + Foo.c      ← 右键点中文件对的一半时
              └── Delete C++ Class: Foo.h + Foo.cpp
```

删除是**全有或全无**契约：未保存 buffer 先中止、确认列出全部文件、进系统回收站可捞回；`Foo.h` 同时配着 `.c` 和 `.cpp` 时两项各删各的，标签明示每个将消失的文件。

**3. 值得上 OOP 的地方就上 OOP。** CProject 整条链是教科书式的结构：基类只声明纯虚接口（`cl-defgeneric`，对裸基类调用即报错），两个语言子类 `:include` 后各自实现匹配与删除，装配文件是唯一"加载即求值"的地方——实例化、基类指针表、钩子挂载全在一个文件里一眼看完：

```
modules/lang/cc/treemacs/      ← 纯定义(零副作用, 顺序无关)
  cc-treemacs-com.el           ← 基类: 领域对象 + 纯虚接口 + 共享契约/引擎
  cc-treemacs-clang.el         ← C 子类: 匹配 .h/.c + C 的删除
  cc-treemacs-cpp.el           ← C++ 子类: 匹配 .h + C++ 源 + 骨架覆写
modules/lang/cc/cc-treemacs.el ← 装配: 单例实例化 + 基类指针表 + 菜单 + 钩子
```

**4. 内置优先，每个包都交代为什么。** 全配置只引入 51 个包（含依赖），构建粘合用 CMake 官方 File API 的思路、窗口管理用 `winner`/`windmove` 这类内置，第三方包只有在真正换来手感时才进清单——理由写在各模块的双语 README 里。

**5. 可批量验证。** 不是口头工程化：

```sh
emacs -Q --batch -l tests/cc-treemacs-test.el   # CProject 全链 36 项, 零依赖跑绿
```

配对解析、菜单门控、删除契约、语言子类继承与多态、抽象类语义（裸基类调纯虚必报错），全部一条命令复验；核心链四个文件孤立 byte-compile 零警告。

---

## ⌨️ 30 秒键位速查

| 键 | 功能 | 模块 |
|---|---|---|
| `C-x b` / `C-s` / `M-y` | buffer 跳转 / 工程内搜索行 / 剪贴板历史 | vertico + consult |
| `M-g i` | 大纲/符号导航（org 标题也吃它） | consult |
| `M-s r` | ripgrep 全工程搜索 | consult |
| `M-o` | 任意窗口一键直达（≥3 窗口弹字母） | ace-window |
| `C-x o` 后连按 `o` | repeat-mode 循环窗口 | 内置 |
| `C-c ←` / `C-c →` | 窗口布局撤销/重做 | winner |
| `C-c s` | iedit 全 buffer 同词多点编辑（isearch 中也可） | multi-edit |
| `M-s h .` | 光标下 symbol 全 buffer 高亮 | 内置 hi-lock |
| `F4` / `C-c l .` | C 头/源文件互切（clangd 优先，缺文件自动建骨架） | cc |
| `C-c m c` / `C-c m b` / `C-c m t` | cmake configure / build / ctest | cmake |
| `F2` | 打开 init.el | view |

## 📚 学习路径（docs/，中文教程系列）

配置本身即教材——每篇一个主题，键位、原理、排错速查齐全：

| 篇 | 主题 | | 篇 | 主题 |
|---|---|---|---|---|
| [00](docs/00_buffer.org) | 缓冲区常用操作 | | [09](docs/09_project.org) | 工程（project.el + treemacs + dashboard） |
| [01](docs/01_window.org) | 窗口操作（windmove/winner/ace-window） | | [10](docs/10_git.org) | 版本控制（magit） |
| [02](docs/02_file.org) | 文件操作 | | [11](docs/11_lsp.org) | 语言智能（eglot + clangd） |
| [03](docs/03_edit.org) | 编辑行为 | | [12](docs/12_dap.org) | 调试（dape） |
| [04](docs/04_search.org) | 搜索与导航 | | [13](docs/13_term.org) | 终端（eat） |
| [05](docs/05_complete.org) | minibuffer 补全（vertico） | | [14](docs/14_modues.org) | 模块架构说明 |
| [06](docs/06_popup.org) | 行内补全（corfu 弹窗） | | [15](docs/15_langfn.org) | lang 模块函数手册（含 CProject 机制注记） |
| [07](docs/07_snippet.org) | 代码片段（yasnippet） | | [16](docs/16_cmake.org) | CMake 工作流 |
| [08](docs/08_multiedit.org) | 批量编辑 | | [17](docs/17_codestyle.org) | 代码风格（C 家族三方同调） |
| [18](docs/18_orgmode.org) | Org 常用参数（#+ 关键字） | | | |

另有：[新手快速上手](docs/quickstartguide.org) · [magit 操作手册](docs/ops.org) · [commit 规范](docs/gcommit.org) · [功能概览](ops.md)

## 🚀 安装

```sh
# 1. 备份旧配置(如有)
mv ~/.emacs.d ~/.emacs.d.bak 2>/dev/null

# 2. clone —— 配置自定位, 放哪都能跑, 惯例是 ~/.emacs.d
git clone ssh://forgejo@magicostar.com/jingpeng/eEmacs.git ~/.emacs.d
cd ~/.emacs.d

# 3. 片段库是子模块, 必须拉取(guard/incw/class 模板都在里面)
git submodule update --init

# 4. 装字体(二选一) —— Maple Mono NF CN
#    CJK 字形严格 2:1 于拉丁宽 => org 表格/终端中英混排对齐, 内置 Nerd Font 图标
#    Arch 系(推荐):  paru -S maplemono-nf-cn-unhinted
#    其他发行版:      ./initmint.sh          # 从 release 下载到 ~/.local/share/fonts
./initmint.sh --check                       # 校验, 应输出 [ok] Maple Mono NF CN -> ...

# 5. 首次启动(需要网络): 自动从 GNU ELPA / MELPA 装齐全部包
emacs

# 6. 重启一次, 完成
```

可选外部依赖（用到哪个装哪个）：

| 工具 | 供谁使用 |
|---|---|
| `ripgrep` | consult-ripgrep 工程搜索 |
| `clangd` | C/C++ 的 LSP（eglot） |
| `gdb` / `gdb-multiarch` | dape 调试（含远程 attach） |
| `python3` | treemacs git 着色（deferred 变体） |

## 🧩 模块索引

每个模块一份双语 README：为什么引入、每个配置项的现值/出厂默认、维护入口。

| 分类 | 模块 |
|---|---|
| config（内置调优） | [view](modules/config/view/README.zh.org) · [org](modules/config/org/README.zh.org) · [edit](modules/config/edit/README.zh.org) · [suppress](modules/config/suppress/README.zh.org) · [compat](modules/config/compat/README.zh.org) · [theme-dracula](modules/config/theme-dracula/README.zh.org) · elpa（无 README, 见 [config.el](modules/config/elpa/config.el)） |
| completion | [vertico](modules/completion/vertico/README.zh.org) · [corfu](modules/completion/corfu/README.zh.org) · [yasnippet](modules/completion/yasnippet/README.zh.org) |
| editor | [undo-tree](modules/editor/undo-tree/README.zh.org) · [hungry-delete](modules/editor/hungry-delete/README.zh.org) · [multi-edit](modules/editor/multi-edit/README.zh.org) |
| display | [dashboard](modules/display/dashboard/README.zh.org) · [treemacs](modules/display/treemacs/README.zh.org) · [ace-window](modules/display/ace-window/README.zh.org) |
| tools | [magit](modules/tools/magit/README.zh.org) · [dape](modules/tools/dape/README.zh.org) · [eat](modules/tools/eat/README.zh.org) |
| lang | [eglot-lsp](modules/lang/eglot-lsp/README.zh.org) · [cmake](modules/lang/cmake/README.zh.org) · [cc](modules/lang/cc/README.zh.org) |

## 🙅 明确不做

- **GTD / agenda / 笔记库**：org 在这里是文档格式，两行出厂默认修正止步
- **evil / vim 键位**：走原生 Emacs 肌肉记忆路线
- **macOS / Windows**：daily driver 是 Arch + KDE Wayland（`emacs-wayland`），只对这条路径负责
- **包堆叠**：51 个包是上限不是起点，新包必须先过"为什么内置做不到"这一关

## License

[MIT](LICENSE)
