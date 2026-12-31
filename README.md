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

- 插件由 44 个裁剪到 **19 个**（清单见[插件清单](#插件清单)）；
- 清掉了会直接报错的失效映射与配置（`smooth_scroll#`、`<F4> :NERDTree`、`<leader>fr*` 的 LeaderF 映射、空转的 YouCompleteMe 配置）；
- 自带 `tools/offline-install.sh`，一条命令在联网机器上把配置 + 插件 + fzf 二进制打成离线包，服务器上解压即装（见[离线安装](#离线安装内网服务器)）。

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

用仓库自带脚本，两步搞定。vim-plug 本体（`autoload/plug.vim`）已随仓库内置，不需要单独下载。

**第 1 步：在联网机器上打包**（在 vim-init 仓库根目录内执行）

```bash
bash tools/offline-install.sh pack
# 输出: ./vim-init-offline-YYYYMMDD.tar.gz
# 也可以指定输出路径: bash tools/offline-install.sh pack /tmp/vim-init-offline.tar.gz
```

脚本会做这些事：

1. 复制配置本体（`init.vim`、`init/`、`plugin/`、`autoload/`、`colors/`、`syntax/` 等，不带 `.git`）；
2. 解析 `init/init-plugins.vim` 里**启用**的 `Plug` 清单，逐个 `git clone --depth 1` 到 `bundles/<插件名>`，并把 commit 记录到 `MANIFEST.tsv`；
3. 从 GitHub Releases 下载对应架构的 `fzf` 二进制放进 `bin/`；
4. 把脚本自身拷成包内的 `install.sh`，打成 `tar.gz`。

可选环境变量：`FZF_ARCH=arm64`（目标服务器是 ARM 时指定，默认 `amd64`）。

**第 2 步：在离线服务器上安装**

```bash
tar xzf vim-init-offline-YYYYMMDD.tar.gz
cd vim-init-offline-YYYYMMDD
bash install.sh
```

`install.sh` 会：把配置装到 `~/.vim/vim-init`、插件装到 `~/.vim/bundles/`（已存在的同名目录和旧配置会先移到 `~/.vim/.backup-<时间戳>/`），把 `fzf` 放到 `~/.local/bin`（`/usr/local/bin` 可写时也放一份），写 `~/.vimrc` 为 `source ~/.vim/vim-init/init.vim`（原有 `.vimrc` 会备份），最后用 Vim 加载一遍做自检并报告错误。

另有 `VIM_DIR`、`VIMRC` 两个环境变量可改安装位置。

**自动构建的离线包**

仓库的 GitHub Actions 会每周一 09:00（北京时间）检查 `master` 是否有新提交，有则自动重新打包并发布到 [Releases](https://github.com/Starrynightzyq/vim-init/releases)（Release 说明里带更新日志），可以直接下载，无需本地打包；也可以在 Actions 页面手动触发 `Weekly Offline Release`。

**服务器上的可选依赖**

| 依赖 | 影响的键位/功能 | 缺失时表现 |
|---|---|---|
| `rg`（ripgrep） | `<leader>g`（`:Rg`） | 该命令报错，`<C-t>` / `<leader>b` 不受影响 |
| `fzf` 二进制 | `<C-t>` / `<leader>g` / `<leader>b` | 提示找不到 fzf（打包脚本已自带，正常不会缺） |
| Vim 带 `+python3` | Python omni 补全、`:Tb` | 这两项功能不定义，其余正常 |

`rg` 可把静态二进制放到 `/usr/local/bin/`。`:Tb` 用到的 `vTbgenerator.py` 已去掉对 `chardet` 的硬依赖，服务器不需要额外装 Python 包。

# 结构

本配置按顺序，由如下几个主要模块组成：

- `init.vim`: 配置入口，设置 runtimepath 检测脚本路径，加载其他脚本。
- `init-basic.vim`: 所有人都能同意的基础配置，去除任何按键和样式定义，保证能用于 `tiny` 模式（没有 `+eval`）。
- `init-config.vim`: 支持 +eval 的非 tiny 配置，初始化 ALT 键支持，功能键键盘码，备份，终端兼容等
- `init-tabsize.vim`: 制表符宽度，是否展开空格等，因为个人差异太大，单独一个文件好更改（Verilog/SV 默认 4 空格，可用 `g:verilog_indent_width` 改成 3；Python/Vim 为 4）。
- `init-plugins.vim`: 插件，使用 vim-plug，按照设定的插件分组进行配置，同时定义 fzf 键位与 Verilog matchit 配对词表。
- `init-style.vim`: 色彩主题，高亮优化，状态栏，更紧凑的标签栏文字等和显示相关的东西。
- `init-keymaps.vim`: 快捷键定义。
- `tools/offline-install.sh`: 离线打包/安装脚本，见[离线安装](#离线安装内网服务器)。

除去 vim-plug 额外安装的插件外，本配置自带一些依赖较大的[插件](https://github.com/skywind3000/vim-init/wiki/Integrated-Plugins)，保证内网连不了网的情况下，把本配置压缩包解压一下就能跑得起来，且基本功能可用，它们都比较简单，往往一两个文件，分布于 `plugin` 和 `autoload` 两个目录中。`colors/` 下另带十余套配色，仓库自带 `colors/seoul256.vim` 的报错问题已修好。

# 插件清单

## 外部插件（vim-plug 管理，19 个）

通过 `g:bundle_group` 控制启用哪些分组（默认全开：`basic`、`filetypes`、`echodoc`、`airline`、`enhanced`）：

| 插件 | 分组 | 功能 | 怎么用 |
|---|---|---|---|
| [justinmk/vim-dirvish](https://github.com/justinmk/vim-dirvish) | 默认 | 目录列表，代替 netrw，可直接在列表里改文件名/增删文件 | `:Dirvish [目录]`；见[文件与搜索](#文件与搜索) |
| [godlygeek/tabular](https://github.com/godlygeek/tabular) | 默认 | 按分隔符把文本列对齐的引擎（按需加载） | `:Tabularize /分隔符`，被 `:Tabspace` 调用；见[对齐与表格](#对齐与表格) |
| [chrisbra/vim-diff-enhanced](https://github.com/chrisbra/vim-diff-enhanced) | 默认 | 给 git diff 提供 histogram / patience 算法 | 无需操作，配合 `vim-signify` 的 `g:signify_vcs_cmds` 生效 |
| [mhinz/vim-signify](https://github.com/mhinz/vim-signify) | `basic` | 左侧符号栏显示 git/svn 的行级新增/删除/修改 | 自动生效；`:SignifyToggle` 开关、`]c`/`[c` 跳 diff 块、`:SignifyDiff` 看差异；见[光标移动与编辑](#光标移动与编辑) |
| [kshenoy/vim-signature](https://github.com/kshenoy/vim-signature) | `basic` | 左侧符号栏显示 marks 字母标签，并提供标记跳转/管理 | `mx` 打标记、`m,`、`` ]` ``、`m/` 等；见 [Marks 标记](#marks-标记) |
| [junegunn/fzf](https://github.com/junegunn/fzf) | `enhanced` | 模糊搜索核心 + 命令行二进制 | 被 fzf.vim 调用；见[文件与搜索](#文件与搜索) |
| [junegunn/fzf.vim](https://github.com/junegunn/fzf.vim) | `enhanced` | 文件 / 内容 / buffer 的模糊搜索界面 | `<C-t>`、`\g`、`\b`；见[文件与搜索](#文件与搜索) |
| [Raimondi/delimitMate](https://github.com/Raimondi/delimitMate) | `enhanced` | 括号、引号自动配对 | 插入模式输入 `( [ { " '` 自动补上闭合符号 |
| [vim-python/python-syntax](https://github.com/vim-python/python-syntax) | `filetypes` | Python 语法高亮增强（含 f-string/async/typing 等） | 打开 `.py` 自动生效；见 [Python](#python) |
| [vim-airline/vim-airline](https://github.com/vim-airline/vim-airline) | `airline` | 状态栏（当前用 `deus` 主题、无 powerline 特殊字符） | 自动生效；`:AirlineToggle` 开关 |
| [vim-airline/vim-airline-themes](https://github.com/vim-airline/vim-airline-themes) | `airline` | airline 主题包（提供 `deus`） | 自动生效，缺它会提示找不到主题 |
| [Shougo/echodoc.vim](https://github.com/Shougo/echodoc.vim) | `echodoc` | 补全时在底部显示函数签名/参数 | 插入模式补全弹窗出现时自动显示 |
| [Starrynightzyq/automatic-verilog](https://github.com/Starrynightzyq/automatic-verilog) | 自选 | Verilog/SV 自动例化、自动声明、模板、RtlTree、生成 testbench | 见 [Verilog SystemVerilog](#verilog-systemverilog) |
| [vim-scripts/AutoComplPop](https://github.com/vim-scripts/AutoComplPop) | 自选 | 输入时自动弹出补全菜单（关键字/omni） | 自动生效；`<C-x><C-o>` 手动触发 omni；见 [Python](#python) |
| [preservim/nerdcommenter](https://github.com/preservim/nerdcommenter) | 自选 | 代码注释/反注释，支持多种注释风格 | `<C-c>`、`\cc`、`\cu` 等；见[注释](#注释) |
| [tpope/vim-surround](https://github.com/tpope/vim-surround) | 自选 | 成对符号（括号、引号、标签）的增改删 | `ys`、`cs`、`ds`；见[文本对象](#文本对象) |
| [junegunn/vim-easy-align](https://github.com/junegunn/vim-easy-align) | 自选 | 交互式按分隔符对齐（比 Tabularize 更直观，带预览） | `:EasyAlign =`、`:LiveEasyAlign =`；见[对齐与表格](#对齐与表格) |
| [dhruvasagar/vim-table-mode](https://github.com/dhruvasagar/vim-table-mode) | 自选 | 写 markdown/文本表格，自动排版列宽 | `\tm` 开关；见[对齐与表格](#对齐与表格) |
| [Yggdroot/indentLine](https://github.com/Yggdroot/indentLine) | 自选 | 用细竖线显示缩进层级（字符 `|¦┆┊`） | 自动生效，`g:indentLine_enabled = 1` |

## 仓库自带插件（`plugin/`、`autoload/`，无需安装）

| 文件 | 功能 | 怎么用 |
|---|---|---|
| `plugin/commentary.vim` | tpope commentary 注释增强 | `gcc` 注释当前行、`gc{motion}`、可视 `gc`；见[注释](#注释) |
| `plugin/argtextobj.vim` | 函数参数文本对象 | `aa` / `ia`（配合 `d`/`c`/`y`）；见[文本对象](#文本对象) |
| `plugin/indent-object.vim` | 缩进块文本对象 | `ai` / `ii`（如 `yii` 复制整个缩进块）；见[文本对象](#文本对象) |
| `plugin/unimpaired.vim` | 成对映射工具库（buffer/quickfix/location 跳转、选项切换等 `<Plug>unimpaired*`） | 本配置未绑定默认键位，需要时自行映射，如 `nmap ]b <Plug>(unimpairedBNext)` |
| `plugin/asyncrun.vim` | 后台异步执行 shell 命令并把输出收进 quickfix | `:AsyncRun make`、`:AsyncStop`；配置里的 F9/F10 相关映射处于注释状态 |
| `plugin/txt.vim` + `syntax/` | 纯文本语法高亮（数字、TODO、注释标记等） | 打开 `.txt`/未知类型文件自动生效 |
| `autoload/plug.vim` | vim-plug 本体 | `:PlugInstall` / `:PlugUpdate` / `:PlugStatus` 等 |
| `autoload/quickmenu.vim` | 弹窗菜单库 | 当前配置未使用 |
| Vim 自带 `matchit.vim` + 配置里的 `b:match_words` | `%` 在各种成对标签间跳转 | `%` / `g%`；见[文本对象](#文本对象) |

# 快捷键

Leader 为默认的 `\`。以下按功能分类，覆盖配置里定义的全部键位（Vim 自带的基础操作如 `dd`、`yy`、`ciw` 不在此列）。

## 窗口与标签页

| 键位 | 模式 | 作用 |
|---|---|---|
| `<leader>1` ~ `<leader>0` | 普通 | 切到第 1~10 个标签页 |
| `<M-1>` ~ `<M-0>` | 普通 / 插入 | 同上（插入模式按完留在插入模式） |
| `<C-Left>` / `<C-Right>` | 普通 | 上一个 / 下一个标签页 |
| `<leader>tl` / `<leader>tr`、`<M-Left>` / `<M-Right>` | 普通 | 把当前标签页左移 / 右移 |
| `<leader>tn` / `<leader>tp` | 普通 | 新建标签页 / 上一个标签页 |
| `<leader>tc` / `<leader>to` | 普通 | 关闭当前标签页 / 只保留当前标签页 |
| `<leader>bn` / `<leader>bp` | 普通 | 下一个 / 上一个 buffer |
| `<M-H>` `<M-L>` `<M-J>` `<M-K>` | 普通 / 插入 / 终端 | 切到左 / 右 / 下 / 上窗口（终端里需 Vim 8.1+ 的 termwinkey） |
| `gf` / `gF` | 普通 | 在新标签页打开光标下的文件（`gF` 带行号解析） |

## 光标移动与编辑

| 键位 | 模式 | 作用 |
|---|---|---|
| `<M-h>` / `<M-l>` | 普通 / 插入 | 普通：按词左移/右移（`b`/`w`）；插入：光标左/右 |
| `<M-j>` / `<M-k>` | 普通 / 插入 | 按**显示行**上下移动（`gj`/`gk`，长行折行时更顺） |
| `<M-y>` | 普通 / 插入 / 可视 | 删除到行尾（`d$`） |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | 普通 / 插入 / 可视 | 等同方向键 ← ↓ ↑ → |
| `<C-a>` / `<C-e>` | 插入 | 行首 / 行尾 |
| `<C-d>` | 插入 | 删除光标处字符（Del） |
| `<C-m>` | 可视 | 选中一个单词后弹出命名风格候选：原样 / 全大写 / 全小写 / `snake_case` / `SNAKE_CASE` / `CamelCase` / 空格分隔 |
| `]c` / `[c` | 普通 | 跳到下 / 上一个 git diff 修改块（`vim-signify`） |
| `gx` | 普通 | 用系统关联程序打开光标下的链接或文件（netrw） |

## 文本对象

| 键位 | 模式 | 作用 |
|---|---|---|
| `%` / `g%` | 普通 / 可视 | matchit：在成对标签间跳转，配对词表由 `init-plugins.vim` 的 `b:match_words` 定义：`begin/end`、`if/else`、`module/endmodule`、`class/endclass`、`program/endprogram`、`function/endfunction`、`task/endtask`、`case/casex/casez/endcase`、`fork/join`、`property/endproperty`、`sequence/endsequence`、`package/endpackage`、`interface/endinterface`、`` `ifdef/`else/`endif `` 等 |
| `aa` / `ia` | 可视 / 操作符后 | 函数参数文本对象（`aa` 含分隔符，`ia` 不含），如 `daa`、`cia` |
| `ai` / `ii` | 可视 / 操作符后 | 缩进块文本对象（`ai` 含外层缩进，`ii` 仅内层），如 `yii`、`dii` |
| `ys{motion}{char}` | 普通 | 给 motion 范围加包围符号，如 `ysiw(` 给当前词套括号、`ysj"` 给两行加引号 |
| `cs{old}{new}` | 普通 | 替换包围符号，如 `cs([` 把 `()` 换成 `[]` |
| `ds{char}` | 普通 | 删除包围符号，如 `ds"` |
| `gcc` / `gc{motion}` / `gc`（可视） | 普通 / 可视 | 注释/反注释当前行或 motion 范围（自带 commentary） |

## 文件与搜索

| 键位 / 命令 | 作用 |
|---|---|
| `<C-t>` | `:Files`：按文件名模糊搜索 |
| `<leader>g` | `:Rg`：全文搜索正则（需要 `rg` 可执行文件） |
| `<leader>b` | `:Buffers`：在已打开的 buffer 间切换 |
| 搜索窗操作 | 结果窗在下方 40% 打开，右侧 50% 预览，`<C-/>` 开关预览；回车时若文件已在某标签页打开则跳过去复用，否则在新标签页打开 |
| `:Dirvish [目录]` | 目录列表（代替 netrw），配合 `gf`、`d`/`R` 等直接操作文件 |
| 目录缓冲区内 `~` | 切到 `~` 目录的列表视图（`Dirvish ~`） |
| `:Rg [关键字]` / `:Files` | fzf 命令也可直接在命令行输入 |

## 注释

| 键位 | 作用 |
|---|---|
| `<C-c>`（普通） | nerdcommenter 切换当前行注释状态，完成后光标移到下一行首个非空白字符（普通模式，不进入插入） |
| `<C-c>`（可视） | 以左对齐方式注释选中行（`<leader>cl`） |
| `<leader>cc` / `<leader>cu` | 注释 / 取消注释 |
| `<leader>c<space>` | 切换注释状态 |
| `<leader>cs` | 生成"文档式"注释块 |
| `<leader>cl` | 左对齐注释 |
| `<leader>ca` | 切换注释符号风格（如 `//` ↔ `/* */`） |
| `gcc` / `gc{motion}` / 可视 `gc` | commentary 的注释/反注释（不依赖 nerdcommenter） |
| `<leader>//` / `<leader>/*` / `<leader>/$` | automatic-verilog：在行尾追加注释 / 插入块注释框 / 注释当前行 |

配置里设了 `g:NERDSpaceDelims = 1`（注释符后自动加空格），并用 `g:NERDCustomDelimiters` 把 Python 的注释符覆盖为 `#`（nerdcommenter 默认是 `# `，会与自动空格叠加成两个空格），由 `NERDSpaceDelims` 统一补一个空格。

## 对齐与表格

| 键位 / 命令 | 作用 |
|---|---|
| `<F6>` | 对齐例化端口行：把行首 `.` 之后的端口名、括号排到固定列 |
| `<F7>` | 对齐 module 端口定义行（逗号与行尾注释对齐） |
| `<F8>` | 对齐 `reg`/`wire` 声明行（分号与说明对齐） |
| `<F9>` | 对齐不含 `input`/`output` 的 module 端口列表（按逗号对齐） |
| `<leader>tm` | 开关 `vim-table-mode`；开启后在表格行输入 `|` 会自动按列补齐，再按 `\tm` 关闭 |
| `:EasyAlign {分隔符}` | 按分隔符对齐当前行/选区，如 `:EasyAlign =`、`:EasyAlign * /`；先 `v` 选中再执行只对齐选区；`:LiveEasyAlign` 可实时预览 |
| `:Tabularize /分隔符` | tabular 引擎的原生命令，例如 `:Tabularize /;`、`:Tabularize /=` |

## Marks 标记

`vim-signature` 把 `ma`~`mz`、`mA`~`mZ` 这些标记显示在左侧符号栏，并支持管理。

| 键位 / 命令 | 作用 |
|---|---|
| `m{a-zA-Z}`（如 `mx`） | 在该行放置字母标记，左侧显示该字母；同一字母再按一次取消 |
| `m,` | 放置下一个可用字母的标记 |
| `m.` | 本行没有标记就放一个，有就删掉 |
| `m-` | 删除当前行所有标记 |
| `m<Space>` | 删除当前 buffer 所有标记 |
| `dm{a-zA-Z}` | 删除指定字母的标记 |
| `]'` / `['` | 跳到下 / 上一个标记所在行（按位置顺序） |
| `']` / `'[` | 跳到下 / 上一个标记所在行（按字母顺序） |
| `` `] `` / `` `[ `` | 跳到下 / 上一个标记的精确位置（按字母顺序） |
| `` ]` `` / `` [` `` | 跳到下 / 上一个标记的精确位置（按位置顺序） |
| `'x` / `` `x `` | Vim 原生：跳到标记 x 的行首 / 精确位置 |
| `m/` | 打开 location list 列出当前 buffer 的标记并跳转 |
| `m[0-9]` | 放置 `! @ # $ % ^ & * (` 这几种符号标记（对应 `SignatureIncludeMarkers`） |
| `]-` / `[-`、`]=` / `[=`、`m?` | 符号标记：跳到下/上一个同类标记、任意类型标记、在 location list 列标记 |
| `:SignatureToggleSigns` | 开关标记在侧栏的显示 |
| `:SignatureRefresh` | 手动刷新标记显示 |
| `:SignatureListBufferMarks` / `:SignatureListGlobalMarks` | 列出当前 buffer / 全局标记 |

## Verilog SystemVerilog

缩进默认 4 空格（`expandtab`），可在 `init-tabsize.vim` 里通过 `g:verilog_indent_width` 改成 3：

```vim
" ~/.vimrc 里 source init.vim 之后加一行（写在 source 之前也有效）
let g:verilog_indent_width = 3     " 默认值 4
```

会话中临时切换：

| 命令 | 作用 |
|---|---|
| `:VerilogIndent 3` | 改全局值，并对已打开的 verilog / systemverilog 缓冲区立即生效；之后新开的文件也用 3 |
| `:VerilogIndent 4` | 切回 4 空格 |
| `:VerilogIndent` | 按当前全局值重设当前缓冲区（不带参数） |
| `:setlocal sw=3 sts=3 ts=3` | 只改当前缓冲区，不动全局值 |

`:Tb` 需要 Vim 带 `+python3`。

**文件头与 module 模板（Verilog / SystemVerilog 共用）**

`.v` 和 `.sv` 共用两套模板文件，都在 `~/.vim/vim-init/templates/`（仓库内 `templates/`）：

| 模板 | 用途 | 覆盖变量 |
|---|---|---|
| `verilog_header.tpl` | 文件头：新建 `.v`/`.sv`、`:Tb`、`<leader>hd` 时生成 | `g:atv_header_tpl` |
| `verilog_module.tpl` | 新建 `.v`/`.sv` 时，文件头之后追加的 module 骨架（`default_nettype`、端口、`endmodule` 等） | `g:atv_module_tpl` |

`init-config.vim` 默认把 `g:atv_header_tpl` / `g:atv_module_tpl` 指向 vim-init 的 `templates/`；插件目录 `~/.vim/bundles/automatic-verilog/templates/` 里也各放了一份内容相同的默认模板，供插件独立使用时兜底。

模板里的占位符在插入时替换：

| 占位符 | 替换为 | 取值 |
|---|---|---|
| `{{project}}` | 项目名 | `g:atv_prject`（上游变量拼写就是 `prject`，默认 `IC_Design`） |
| `{{device}}` | 器件/工艺 | `g:atv_device`（默认 `ASIC`） |
| `{{author}}` | 作者 | `g:atv_author` |
| `{{email}}` | 邮箱 | `g:atv_email` |
| `{{website}}` | 网址 | `g:atv_website` |
| `{{company}}` | 公司名 | `g:atv_company`（默认空） |
| `{{filename}}` | 当前文件名 | `expand('%')` |
| `{{year}}` / `{{date}}` | 年 / `YYYY/MM/DD` | 插入时的系统时间 |
| `{{create_time}}` / `{{last_modified}}` | `YYYY/MM/DD HH:MM` | 插入时的系统时间 |
| `{{modulename}}` | 模块名（module 模板常用） | 当前文件名去掉目录和扩展名，如 `rtl/top.v` → `top` |

`verilog_module.tpl` 默认内容：

```verilog
`default_nettype none
`ifndef DLY
`define DLY #1
`endif

module {{modulename}}
#()
(
   input  wire    clock_core   ,
   input  wire    resetn_core  ,
);

endmodule // {{modulename}}

`default_nettype wire
```

**修改方式**

- 只改作者/项目等字段：在 `~/.vimrc` 设置 `g:atv_author`、`g:atv_company`、`g:atv_prject`、`g:atv_device`、`g:atv_email`、`g:atv_website`，重启 Vim 生效（这些值在插件加载时读取）。
- 改文件头格式/增删行：直接编辑 `~/.vim/vim-init/templates/verilog_header.tpl`（或仓库的 `templates/verilog_header.tpl`），支持直接写静态内容和 `{{...}}` 占位符；行数可自由增减，新建模板与自动更新不再依赖固定行号。
- 改新建文件的 module 骨架（默认端口列表、参数、`default_nettype` 等）：直接编辑 `~/.vim/vim-init/templates/verilog_module.tpl`，可用 `{{modulename}}` 以及上表所有占位符，行数可自由增删。
- 换用其他模板文件：在 `~/.vimrc` 中设置 `let g:atv_header_tpl = expand('~/my/verilog_header.tpl')` 和/或 `let g:atv_module_tpl = expand('~/my/verilog_module.tpl')`（未设置时按上述默认路径查找）。
- 两个约定：首行需保留 `// +FHDR`，否则不能识别已有文件头会重复插入；`// Last Modified` 行会按保存动作自动刷新时间（`.v` 和 `.sv` 都支持），若改掉该标签文字则不再自动更新；修改记录行的日期/作者列间距是按模板原样输出的，作者名长度变化时自行调整模板里的空格。

**声明与对齐**

| 键位 / 命令 | 作用 |
|---|---|
| `<leader>dw` / `<leader>dr` | 把光标下的信号声明成 `wire x;` / `reg x;` 并插到当前行之后 |
| `<leader>i` | 声明为 `input x,` |
| `<leader>ow` / `<leader>dor` | 声明为 `output wire x,` / `output reg x,` |
| `<F6>` ~ `<F9>` | 对齐（同[对齐与表格](#对齐与表格)） |
| `:Vdfmt` | 选中多行后：把 `input wire`、`output reg`、`wire [`、`reg  [` 等写法规范化，去掉 `[ ]` 内多余空格，并固定列对齐：每行缩进 4 空格（跟随 `g:verilog_indent_width`）、位宽 `[ ]` 对齐第 17 列、信号名对齐第 41 列、信号名后的 `,` / `;` 对齐第 79 列、`//` 注释对齐第 81 列；端口声明与模块内部 `wire`/`reg`/`logic` 定义同样处理，数组维度（如 `mem [0:255]`）跟在信号名后；注释原样保留（不修改注释内任何字符） |
| `:Tabspace` | 选中多行后：用 Tabularize 按"空格+非空格"边界对齐（`Tabularize / [^ ]/l0`） |
| `:NC [起始号]` | 在第一个或某列插入递增序号（默认从 0 开始），用于批量生成例化名/位号 |

**automatic-verilog 自动化**

| 键位 / 命令 | 作用 |
|---|---|
| `<leader>ai` | `AutoInst`：根据光标处模块名自动生成例化（`/*autoinst*/` 标记处可重复刷新），支持跨目录搜索 `.v`、自动补 `input/output`、新增/删除端口标注 `//INST_NEW` / `//INST_DEL` |
| `<leader>ap` | `AutoPara`：自动生成/刷新参数例化（`/*autopara*/`），支持 `.A(A)` 或 `.A(5)` 写法 |
| `<S-F5>` | `AutoParaValue`：参数例化取值 |
| `<S-F6>` | `AutoReg`：按 `always`/端口定义自动补齐 `reg` 声明 |
| `<S-F7>` | `AutoWire`：按例化/`assign` 自动补齐 `wire` 声明 |
| `<S-F8>` | `AutoDef`：`AutoWire` + `AutoReg` 合并去重声明 |
| `<F5>` | `:RtlTree`：在侧栏按层次浏览模块（内部集成 tag，跨目录可用） |
| `:Tb` | 生成 testbench：在当前文件基础上生成 `tb_xxx.v` 并按文件头模板添加文件头 |
| `<leader>al` | 插入带异步复位的 `always @(posedge clk or negedge rst_n)` 模板（`AlBpn`） |
| `<leader>aa` | 插入组合逻辑 `always @(*)` 模板（`AlB`） |
| `<leader>hd` | 按文件头模板在文件顶部插入 `// +FHDR` 文件头（已有则不重复加） |
| `<C-F8>` | `Invert`：翻转时序波形中的信号值（写 tb 时造数据用） |
| `<F2>` | 插入模式：插入当天日期 `YYYY/MM/DD` |
| `<leader>//` / `<leader>/*` / `<leader>/$` | 行尾注释 / 块注释框 / 当前行注释（见[注释](#注释)） |
| `<leader>fsm` | 上游 `VerilogFSM()` 目前是空实现，按下无效果（映射保留，等上游补全） |

## Python

| 项 | 说明 |
|---|---|
| 语法高亮 | `vim-python/python-syntax` 增强（f-string、async、类型注解等） |
| 缩进 | `expandtab`，`shiftwidth=4` |
| 自动补全 | `AutoComplPop` 在输入时自动弹菜单；内容来自 Vim 内建 omni 补全，**需要 Vim 带 `+python3`**（否则只有关键字补全）；`<C-x><C-o>` 手动触发 omni |
| 函数签名 | `echodoc` 在底部显示当前函数的参数列表 |
| 括号配对 | `delimitMate` 自动补全 `(` `[` `{` 与引号 |
| 注释 | `<C-c>` 或 `gcc`，按 `#` 注释；`g:NERDCustomDelimiters` 把 Python 注释符覆盖为 `#`，避免双空格 |
| 命名转换 | 可视选中单词后 `<C-m>`，在 `snake_case` / `CamelCase` 之间切换 |

## 自定义命令

| 命令 | 说明 |
|---|---|
| `:VerilogIndent [3\|4]` | 设置 Verilog / SystemVerilog 缩进宽度（默认 4 空格），见[Verilog SystemVerilog](#verilog-systemverilog) |
| `:Vdfmt` | Verilog 信号声明规范化 + 固定列对齐（缩进 4 格 / 位宽 17 列 / 信号名 41 列 / `,` `;` 79 列 / 注释 81 列；可视范围，也可用 `:10,20Vdfmt` 指定范围）；端口声明和模块内部 `wire`/`reg`/`logic` 定义均处理；位宽支持字面量与 `parameter` 表达式（如 `[WIDTH-1:0]`、`[clog2(DEPTH)-1:0]`，`[ ]` 内空格会被压缩）；位宽或信号名超长时至少保留 1 个空格并整体顺延、不截断（超长部分之后的列在该行内不再对齐）；纯注释行、多声明行、带内联赋值（`wire x = ...;`）、块注释行、`)` 收尾行不参与 |
| `:Tabspace` | Tabularize 按空格对齐（可视范围） |
| `:NC [起始号]` | 选区列插入递增序号 |
| `:DiffOrig` | 新开分屏与原文件做 diff，看当前改动 |
| `:LoadScript {file}` | 重新加载本仓库 `init/` 下的某个脚本，如 `:LoadScript init/init-keymaps.vim` |
| `:AsyncRun {cmd}` / `:AsyncStop` | 异步执行命令到 quickfix（自带 asyncrun） |
| `:PlugInstall` / `:PlugStatus` / `:PlugUpdate` | vim-plug 命令 |

# 帮助

既然是全中文注释，帮助主要看 [init-keymaps.vim](https://github.com/Starrynightzyq/vim-init/blob/master/init/init-keymaps.vim) 和 [init-plugins.vim](https://github.com/Starrynightzyq/vim-init/blob/master/init/init-plugins.vim) 两个文件，每个点我都写满了注释了，也是未来你自己可能修改的最多的两个文件。每次你修改或者调试了单个 .vim 配置文件后，命令行输入 `:so %` 即可重新载入，so 是 `source` 的简写，意思是加载脚本，`%` 代表当前正在编辑脚本的名字。

# Credit

- 上游框架：[skywind3000/vim-init](https://github.com/skywind3000/vim-init)
- Verilog/SV 自动化：[HonkW93/automatic-verilog](https://github.com/HonkW93/automatic-verilog)
