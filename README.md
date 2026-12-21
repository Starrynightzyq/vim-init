# 前言

轻量级 Vim 配置框架，全中文注释，这既是一份合理的轻量级配置，更是一份简明教程。话说，网上的 Vim 配置多的数不过来，这里又做一个干嘛？这些配置都有一些问题：

- 注释不够，很多配置就是劈里啪啦一堆 VimScript 看的人一头雾水，新人顶多只能 “用”，没法跟着 “学”。
- 大部分都是针对 Vim 7 以前的版本，太过陈旧，对 8.0/8.1 以后的各种现代编辑器特征支持不足。
- 模块化不够好，全部塞在一个几百行的 `vimrc` 文件里，各部分搅在一起，增改都比较麻烦。
- 插件没有分组，不能根据需要灵活选择功能组，所有插件一上就全上了，要禁止就是进去注释代码。
- 它们有很多错误的地方，比如中文编码都没设对，很多 Windows 下的 PowerShell 脚本都打开不了。
- 错误的习惯，比如把 jk 映射成 ESC 的，顺着从 a 打倒 z 都打不流畅，输入个 `Dijkstra` 都输入不了。
- 对 C/C++ 开发支持不足。

还有不少插件自己给设置门槛的，比如把方向键禁用掉，我见过很多才用 Vim 的新人，大部分都呆在插入模式下，保存文件才会退出一下，至少人家开始用了，等到熟练了，该用 hjkl 的时候自然会去用。你这上来就把方向键和鼠标禁止了，除了阻挡新人外，我不知道有什么作用。

总之，山寨居多，还有某些著名的广为流传的 Vim 配置，我都不想点名了，把 Leader 键映射成逗号了，它不知道逗号/分号在 Vim 里是用来定位 f/t 搜索的下一个/上一个结果的么？就和 n/N 定位斜杠搜索一样。把 Leader 定义成空格我都还觉得挺科学，定义成逗号和分号的这些配置，是在把错误的用法源源不断的交给未来的新用户。

所以网上缺一份合理的轻量级配置，适合新人学习那种，于是有了这个项目。

# 本仓库说明

本仓库 fork 自 [skywind3000/vim-init](https://github.com/skywind3000/vim-init)，按 **Verilog / SystemVerilog / Python** 的日常工作流做过精简：

- 插件由 44 个裁剪到 **18 个**（见下方“插件清单”），去掉与工作流无关、重复或从未启用的插件；
- 清掉了会直接报错的失效映射与配置（`smooth_scroll#`、`<F4> :NERDTree`、`<leader>fr*` 的 LeaderF 映射、空转的 YouCompleteMe 配置）；
- 保留 `automatic-verilog`（自动例化/声明、RtlTree、`:Tb`）、`vim-table-mode`、`fzf`、`vim-airline` 等常用件。

环境要求：**Vim 8.0+（huge 版本，需 `+eval`）**，已在 Vim 8.0.1763 与 Vim 9.x 上验证。`+python3` 用于 Python omni 补全与 `:Tb`，缺失时这两项功能不可用，其余不受影响。

# 安装

## 在线安装

将项目克隆到你喜欢的目录内，比如 `~/.vim` 内：

```bash
cd ~/.vim
git clone https://github.com/Starrynightzyq/vim-init.git
```

然后创建你的 `~/.vimrc` 文件，里面只有一句话：

```VimL
source ~/.vim/vim-init/init.vim
```

请调整你的终端软件，确保对 ALT 键的支持，以及 Backspace 键发送正确扫描码：

[终端软件下正确支持 ALT 键和 Backspace 键](https://github.com/skywind3000/vim-init/wiki/Setup-terminals-to-support-ALT-and-Backspace-correctly)

然后启动 Vim，在命令行运行 `:PlugInstall` 安装依赖插件即可。

## 离线安装（内网服务器）

vim-plug 本体（`autoload/plug.vim`）已随仓库内置，**不需要**单独下载。只需把插件提前下好打包。

**1) 在联网机器上准备**

```bash
mkdir -p ~/.vim && cd ~/.vim
git clone https://github.com/Starrynightzyq/vim-init.git
echo 'source ~/.vim/vim-init/init.vim' > ~/.vimrc

# 按配置里启用的 Plug 清单批量下载到 ~/.vim/bundles/<插件名>
mkdir -p ~/.vim/bundles
grep -E '^[[:space:]]*Plug[[:space:]]' ~/.vim/vim-init/init/init-plugins.vim \
  | grep -vE '^[[:space:]]*"' \
  | sed -E "s/.*Plug '([^']+)'.*/\1/" | sort -u | while read repo; do
      name="${repo##*/}"
      [ -d ~/.vim/bundles/"$name" ] || \
        git clone --depth 1 "https://github.com/${repo}.git" ~/.vim/bundles/"$name"
    done

# fzf 需要二进制：生成后会在 fzf 目录的 bin/ 下
cd ~/.vim/bundles/fzf && ./install --bin
```

验证联网机器本身能正常启动（进出无报错）：

```bash
vim -c 'qa!'
```

**2) 打包**

```bash
cd ~ && tar czf vim-offline.tar.gz .vim .vimrc
```

**3) 在离线服务器上解压**

```bash
tar xzf vim-offline.tar.gz -C ~/
```

**4) 服务器上的可选依赖**

| 依赖 | 影响的键位/功能 | 缺失时表现 |
|---|---|---|
| `rg`（ripgrep） | `<leader>g`（`:Rg`） | 命令报错，其余搜索（`<C-t>`/`<leader>b`）不受影响 |
| `fzf` 二进制 | `<C-t>` / `<leader>g` / `<leader>b` | `:Files` 等提示找不到 fzf |
| Vim 带 `+python3` | Python omni 补全、`:Tb` | 这两项功能不定义，其余正常 |

把 `fzf`、`rg` 的静态二进制放进服务器 `PATH`（如 `/usr/local/bin`）即可。`:Tb` 用的 `automatic-verilog/plugin/vTbgenerator.py` 早期版本硬依赖 `chardet`，现已改为容错导入（缺失时不影响生成）。

# 结构

本配置按顺序，由如下几个主要模块组成：

- `init.vim`: 配置入口，设置 runtimepath 检测脚本路径，加载其他脚本。
- `init-basic.vim`: 所有人都能同意的基础配置，去除任何按键和样式定义，保证能用于 `tiny` 模式（没有 `+eval`）。
- `init-config.vim`: 支持 +eval 的非 tiny 配置，初始化 ALT 键支持，功能键键盘码，备份，终端兼容等
- `init-tabsize.vim`: 制表符宽度，是否展开空格等，因为个人差异太大，单独一个文件好更改。
- `init-plugins.vim`: 插件，使用 vim-plug，按照设定的插件分组进行配置。
- `init-style.vim`: 色彩主题，高亮优化，状态栏，更紧凑的标签栏文字等和显示相关的东西。
- `init-keymaps.vim`: 快捷键定义。

最好 fork 一份到你自己的仓库，然后不断修改，把它修改成你自己的东西，平时要更新时到这里同步下上游仓库，然后自己合并一下即可。

除去 vim-plug 额外安装的插件外，本配置自带一些依赖较大的[插件](https://github.com/skywind3000/vim-init/wiki/Integrated-Plugins)，保证内网连不了网的情况下，把本配置压缩包解压一下就能跑得起来，且基本功能可用，它们都比较简单，往往一两个文件，分布于 `plugin` 和 `autoload` 两个目录中（`commentary`、`unimpaired`、`argtextobj`、`indent-object`、`asyncrun` 等），你可以根据自己需要增改；`colors/` 下另带十余套配色，`seoul256.vim` 的兼容性问题已修好。

# 插件清单

通过 `g:bundle_group` 控制启用哪些分组（默认全开：`basic`、`filetypes`、`echodoc`、`airline`、`enhanced`）：

| 分组 | 插件 | 用途 |
|---|---|---|
| 默认（无条件） | `justinmk/vim-dirvish` | 目录浏览（代替 netrw） |
| 默认（无条件） | `godlygeek/tabular` | `:Tabularize` 对齐（按需加载） |
| 默认（无条件） | `chrisbra/vim-diff-enhanced` | histogram / patience diff 算法 |
| `basic` | `mhinz/vim-signify` | 侧边栏显示 git/svn 的行级增删改标记 |
| `enhanced` | `junegunn/fzf`、`junegunn/fzf.vim` | 文件 / 内容 / buffer 模糊搜索 |
| `enhanced` | `Raimondi/delimitMate` | 括号、引号自动配对 |
| `filetypes` | `vim-python/python-syntax` | Python 语法增强 |
| `airline` | `vim-airline/vim-airline`、`vim-airline-themes` | 状态栏（`deus` 主题） |
| `echodoc` | `Shougo/echodoc.vim` | 补全时在底部显示函数签名 |
| 自选 | `Starrynightzyq/automatic-verilog` | Verilog/SV 自动例化、声明、RtlTree、`:Tb` |
| 自选 | `vim-scripts/AutoComplPop` | 自动弹出补全菜单 |
| 自选 | `preservim/nerdcommenter` | 注释（`<C-c>`） |
| 自选 | `tpope/vim-surround` | 包围符号编辑 |
| 自选 | `junegunn/vim-easy-align` | 按分隔符对齐 |
| 自选 | `dhruvasagar/vim-table-mode` | 表格编辑（`<leader>tm`） |
| 自选 | `Yggdroot/indentLine` | 缩进对齐线 |

# 帮助

既然是全中文注释，帮助主要看 [init-keymaps.vim](https://github.com/Starrynightzyq/vim-init/blob/master/init/init-keymaps.vim) 和 [init-plugins.vim](https://github.com/Starrynightzyq/vim-init/blob/master/init/init-plugins.vim) 两个文件，每个点我都写满了注释了，也是未来你自己可能修改的最多的两个文件。每次你修改或者调试了单个 .vim 配置文件后，命令行输入 `:so %` 即可重新载入，so 是 `source` 的简写，意思是加载脚本，`%` 代表当前正在编辑脚本的名字。

# Credit

- 上游框架：[skywind3000/vim-init](https://github.com/skywind3000/vim-init)
- Verilog/SV 自动化：[HonkW93/automatic-verilog](https://github.com/HonkW93/automatic-verilog)

# Usage

## 通用

| 键位 | 作用 |
|---|---|
| `<leader>` | 默认 `\` |
| `<leader>1` ~ `<leader>0`、`<M-1>` ~ `<M-0>` | 切到第 1~10 个标签页 |
| `<leader>tn` / `tp` / `tc` / `to` | 标签页：新建 / 上一个 / 关闭 / 只留当前 |
| `<leader>tl` / `tr` | 标签页左移 / 右移 |
| `<leader>bn` / `bp` | 下一个 / 上一个 buffer |
| `<M-H/J/K/L>`（普通/插入模式） | 上下左右切换窗口 |
| `<M-j>` / `<M-k>` | 按显示行上下移动（长行折行时） |
| `<M-y>` | 删除到行尾 |
| `<C-a>` / `<C-e>`（插入模式） | 行首 / 行尾 |
| 终端模式 `<M-H/J/K/L>` | 在 split 窗口间切换 |
| `gf` / `gF` | 在新标签页中打开光标下的文件 |
| `<C-Left>` / `<C-Right>` | 上一个 / 下一个标签页 |

## 搜索（fzf）

| 键位 | 作用 |
|---|---|
| `<C-t>` | `:Files`，按文件名搜索 |
| `<leader>g` | `:Rg`，全文搜正则（需要 `rg`） |
| `<leader>b` | `:Buffers`，切换已打开文件 |

搜索结果在下 40% 打开，右侧有预览窗，`<C-/>` 开关预览；回车时若文件已打开则复用所在标签页，否则新标签打开。

## 编辑

| 键位 | 插件 | 作用 |
|---|---|---|
| `<C-c>` | nerdcommenter | 注释 / 取消注释（普通、可视模式） |
| `ys` / `cs` / `ds`（后接字符） | vim-surround | 添加 / 修改 / 删除包围符号 |
| `<leader>tm` | vim-table-mode | 开关表格模式 |
| `]b` / `[b` 等 | unimpaired（自带） | buffer 跳转等成对操作 |

侧栏（signcolumn）固定显示：`vim-signify` 给出 git/svn 的行级改动标记（`+` 新增、`_` 删除、`~` 修改、`‾` 首行删除被删），`indentLine` 显示缩进线。

## Verilog / SystemVerilog

缩进为 3 空格（`init-tabsize.vim` 里 `FileType verilog,systemverilog` 单独设置）。

| 键位 / 命令 | 作用 |
|---|---|
| `;dw` / `;dr` | 把光标下的信号声明成 `wire` / `reg` 并结束当前行 |
| `;i` | 声明为 `input` |
| `;ow` / `;dor` | 声明为 `output wire` / `output reg` |
| `<F6>` ~ `<F9>` | 对齐 `.port ( )`、module 端口、reg/wire 声明、`;` 序列 |
| `<F5>` | `:RtlTree`，浏览模块层次 |
| `<leader>ai` / `<leader>ap` | `AutoInst` 自动例化 / `AutoPara` 自动填参数 |
| `<S-F5>` ~ `<S-F8>` | `AutoParaValue` / `AutoReg` / `AutoWire` / `AutoDef` |
| `;//` / `;/*` / `;/$` | 行尾注释 / 块注释 / 当前行注释 |
| `<F2>`（插入模式） | 插入当天日期 |
| `<C-F8>` | 翻转时序波形（`Invert`） |
| `:Tb` | 生成 testbench（需 Vim 带 `+python3`） |
| `:'<,'>Vdfmt` | 规范信号声明写法（`input wire`、`[W-1:0]`）并做列对齐（可视范围） |
| `:'<,'>Tabspace` | 用 `:Tabularize` 按空格对齐（可视范围） |
| `:NC [起始号]` | 在选区的一列插入递增序号，默认从 0 开始 |

## Python

| 项 | 说明 |
|---|---|
| 语法 | `vim-python/python-syntax` 增强高亮 |
| 缩进 | `expandtab`，`shiftwidth=4` |
| 补全 | `AutoComplPop` 自动弹菜单；`<C-x><C-o>` 手动触发 omni 补全（需 Vim 带 `+python3`） |
| 签名 | `echodoc` 在底部显示函数参数 |
