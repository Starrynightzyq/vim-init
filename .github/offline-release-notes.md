## vim-init 离线完整包（{{TAG}}）

适用于**无外网 / 受限内网**的 Linux 服务器，解压后一条命令即可装好整套 Vim 配置。
本包由 GitHub Actions 每周一自动构建：只有自上一个 Release 以来 `master` 有新提交时才会重新发布。

### 更新内容

{{CHANGELOG}}

{{COMPARE_LINE}}

### 包含内容

- `vim-init` 配置（commit `{{COMMIT}}`：`init.vim` + `init/` + `plugin/` + `autoload/` + `colors/` + `syntax/` + `templates/` + `tools/`）
- 19 个插件（按 `init/init-plugins.vim` 清单打包）
- `fzf` 二进制（linux/amd64）
- `MANIFEST.tsv`：每个插件的来源仓库与 commit
- `VIM_INIT_COMMIT`：打包时的 vim-init commit
- `install.sh`：安装脚本（自动备份旧配置）

> 更新日志只列出 vim-init 主干（first-parent）的提交；插件随上游最新版本打包，各自的来源与 commit 见包内 `MANIFEST.tsv`。

### 安装方法

在离线服务器上执行：

```bash
# 1) 上传本页的 {{ASSET}} 到服务器，然后解压
tar xzf {{ASSET}}

# 2) 进入目录并执行安装（不需要 root 也可以）
cd vim-init-offline-{{PACK_DATE}}
bash install.sh
```

安装脚本会做这些事：

1. 把配置装到 `~/.vim/vim-init/`（旧的 `~/.vim/vim-init` 会备份到 `~/.vim/.backup-<时间戳>/`）
2. 把插件装到 `~/.vim/bundles/`（旧插件同样备份）
3. 把 `fzf` 装到 `~/.local/bin/fzf`（若 `/usr/local/bin` 可写也会放一份）
4. 在 `~/.vimrc` 写入/确认 `source ~/.vim/vim-init/init.vim`（原 `~/.vimrc` 先备份）
5. 启动一次 Vim 做自检，有报错会直接列出来

### 自定义安装路径

```bash
VIM_DIR=/path/to/.vim VIMRC=/path/to/.vimrc bash install.sh
```

### 注意事项

- **架构**：包内 `fzf` 为 `linux/amd64`（x86_64）。若服务器是 arm64，请在本机联网环境用 `FZF_ARCH=arm64 bash tools/offline-install.sh pack` 重新打包；不装 fzf 也能正常使用其余功能，只是 `<C-t>` / `<leader>g` / `<leader>b` 不可用。
- **ripgrep**：`<leader>g` 需要 `rg`，离线包未包含；把静态 `rg` 放到 `/usr/local/bin/` 即可。
- **Python 补全**：需要 Vim 编译了 `+python3`；没有时 Python omni 补全（`C-x C-o`）与 `:Tb` 不可用，其余功能不受影响。
- **Vim 版本**：适用于 Vim 8.0 及以上（已在 8.0.1763 与 9.x 验证）。
- **旧版升级**：直接覆盖安装即可，脚本会自动备份；快捷键与插件说明详见包内 `README.md`。

### 校验

```bash
sha256sum {{ASSET}}
# {{SHA256}}
```
