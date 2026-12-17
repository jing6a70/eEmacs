# Apex Emacs

个人 Emacs 配置，加载入口为 `init.el`。

## 字体依赖（必需）

本配置的默认字体是 **Maple Mono NF CN**（`early-init.el` 中指定）：

- CJK 字形严格 = 2 倍拉丁字宽，org 表格 / 终端的中英混排对齐；
- NF 变体内置 Nerd Font 图标，以后 treemacs-nerd-icons 免装图标字体。

没装它启动不会报错，但会回退到系统默认字体：中英混排错位、图标缺失。

## git clone 后的操作流程

```sh
# 1. 备份旧配置(如有)
mv ~/.emacs.d ~/.emacs.d.bak 2>/dev/null

# 2. clone
#    配置自定位(init.el 用 file-truename 取实际目录), 放哪都能跑, 惯例是 ~/.emacs.d
git clone ssh://forgejo@magicostar.com/jingpeng/eEmacs.git ~/.emacs.d
cd ~/.emacs.d

# 3. 装字体(二选一)
#    Arch 系 —— 推荐, 包管理器统一升级:
paru -S maplemono-nf-cn-unhinted
#    其他发行版 —— 脚本从 release 下载基础字重到 ~/.local/share/fonts:
./initmint.sh

# 4. 校验
./initmint.sh --check    # 应输出 [ok] Maple Mono NF CN -> ...

# 5. 首次启动(需要网络)
#    会从 GNU ELPA / MELPA 自动安装全部包; eglot 1.26 装完提示重启一次
emacs

# 6. 重启 Emacs, 完成
```

可选外部依赖（用到哪个装哪个）：

| 工具 | 供谁使用 |
|---|---|
| `ripgrep` | consult-ripgrep 工程搜索 |
| `clangd` | C/C++ 的 LSP（eglot） |
| `gdb` / `gdb-multiarch` | dape 调试（含远程 attach） |
| `python3` | treemacs git 着色（deferred 变体） |

## 文档

- 功能概览：[ops.md](ops.md)
- 配置说明：[docs/config.md](docs/config.md)
- 提交信息规范：[docs/gcommit.org](docs/gcommit.org)
- magit 配置与命令：[modules/tools/magit/README.zh.org](modules/tools/magit/README.zh.org)
- magit 操作手册：[docs/ops.org](docs/ops.org)
- 工程与侧栏：[docs/project.md](docs/project.md)
- dape 调试：[docs/debug.md](docs/debug.md)
- 批量编辑：[docs/multi-edit.md](docs/multi-edit.md)
- 撤销树：[docs/undo-tree.md](docs/undo-tree.md)
- 行内补全：[docs/corfu.md](docs/corfu.md)
- 代码片段：[docs/yasnippet.md](docs/yasnippet.md)
- LSP（Eglot）：[docs/eglot.md](docs/eglot.md)
