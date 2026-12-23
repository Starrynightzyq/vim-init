#!/usr/bin/env bash
#==============================================================================
# vim-init 离线安装脚本
#
#   联网机器上执行：
#       bash tools/offline-install.sh pack [输出tar路径]
#   离线服务器上执行（解压后）：
#       bash install.sh
#
# pack 会把本仓库配置 + 全部插件（按 init/init-plugins.vim 的 Plug 清单）
# + fzf 二进制打成一个 tar.gz；服务器上解压后运行 install.sh 即可装到
# ~/.vim 并写好 ~/.vimrc。
#
# 可选环境变量：
#   FZF_ARCH=amd64|arm64   目标服务器架构（默认 amd64）
#   VIM_DIR=/path/.vim     安装目录（默认 ~/.vim）
#   VIMRC=/path/.vimrc     配置文件（默认 ~/.vimrc）
#==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"

info() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
	cat <<'EOF'
vim-init 离线安装脚本

用法:
  # 1) 在联网机器上（在 vim-init 仓库根目录内执行）下载插件并打包
  bash tools/offline-install.sh pack [输出路径.tar.gz]

  # 2) 把生成的 tar.gz 拷到离线服务器，解压后进入目录执行
  tar xzf vim-init-offline-YYYYMMDD.tar.gz
  cd vim-init-offline-YYYYMMDD
  bash install.sh

环境变量:
  FZF_ARCH=amd64|arm64   目标服务器架构，默认 amd64（x86_64）
  VIM_DIR=/path/.vim     安装目录，默认 ~/.vim
  VIMRC=/path/.vimrc     配置文件，默认 ~/.vimrc
EOF
}

#------------------------------------------------------------------------------
# 工具
#------------------------------------------------------------------------------
have() { command -v "$1" >/dev/null 2>&1; }

# 从 init-plugins.vim 里解析出启用的 Plug 仓库列表（user/repo）
list_plugins() {
	local file="$1"
	grep -E '^[[:space:]]*Plug[[:space:]]' "$file" \
		| grep -vE '^[[:space:]]*"' \
		| sed -E "s/.*Plug[[:space:]]+'([^']+)'.*/\1/" \
		| sort -u
}

# 下载 fzf 静态二进制（默认 linux/amd64），输出到 $1/bin/fzf
fetch_fzf() {
	local out_dir="$1"
local arch="${FZF_ARCH:-amd64}"
	local os="linux"
	local loc tag ver url

	case "$arch" in
		amd64 | x86_64) arch="amd64" ;;
		arm64 | aarch64) arch="arm64" ;;
		*) die "不支持的 FZF_ARCH: $arch（可选 amd64 / arm64）" ;;
	esac

	# 用 releases/latest 的重定向取最新 tag，避免走 API（未认证请求容易被限流）
	loc="$(curl -fsSI --max-time 20 https://github.com/junegunn/fzf/releases/latest 2>/dev/null \
		| tr -d '\r' | awk 'tolower($1)=="location:"{print $2}' | tail -1)"
	tag="${loc##*/}"
	if [ -z "$tag" ] || [ "$tag" = "latest" ]; then
		warn "无法获取 fzf 最新版本号（网络受限？），跳过 fzf 二进制"
		return 1
	fi
	ver="${tag#v}"
	url="https://github.com/junegunn/fzf/releases/download/${tag}/fzf-${ver}-${os}_${arch}.tar.gz"

	local tmp
	tmp="$(mktemp -d)"
	if ! curl -fsSL --max-time 120 "$url" -o "$tmp/fzf.tar.gz"; then
		rm -rf "$tmp"
		warn "下载 fzf 失败: $url"
		return 1
	fi
	if ! tar xzf "$tmp/fzf.tar.gz" -C "$tmp" fzf; then
		rm -rf "$tmp"
		warn "fzf 压缩包解压失败"
		return 1
	fi
	mkdir -p "$out_dir"
	cp "$tmp/fzf" "$out_dir/fzf"
	chmod +x "$out_dir/fzf"
	rm -rf "$tmp"
	info "fzf 二进制已下载（${os}/${arch}）"
	return 0
}

#------------------------------------------------------------------------------
# pack：联网机器上打包
#------------------------------------------------------------------------------
do_pack() {
	local out="${1:-}"
	local repo_root
	repo_root="$(cd "$SCRIPT_DIR/.." && pwd)"

	[ -f "$repo_root/init.vim" ] && [ -f "$repo_root/init/init-plugins.vim" ] \
		|| die "pack 需要在 vim-init 仓库内运行（找不到 init.vim），当前脚本位于: $SCRIPT_DIR"
	have git || die "需要 git"
	have tar || die "需要 tar"

	if [ -z "$out" ]; then
		out="$(pwd)/vim-init-offline-$(date +%Y%m%d).tar.gz"
	fi
	case "$out" in
		/*) ;;
		*) out="$(pwd)/$out" ;;
	esac

	local ts pkg_name work
	ts="$(date +%Y%m%d)"
	pkg_name="vim-init-offline-$ts"
	work="$(mktemp -d)"
	local pkg="$work/$pkg_name"
	mkdir -p "$pkg/vim-init" "$pkg/bundles" "$pkg/bin"

	info "仓库: $repo_root"
	info "临时目录: $pkg"

	# 1) 复制配置本体（不带 .git）
	info "复制配置本体..."
	local item
	for item in init.vim init plugin autoload colors syntax templates tools README.md LICENSE; do
		[ -e "$repo_root/$item" ] || continue
		cp -a "$repo_root/$item" "$pkg/vim-init/"
	done

	# 2) 按清单下载插件
	local list
	list="$(list_plugins "$repo_root/init/init-plugins.vim")"
	local count
	count="$(printf '%s\n' "$list" | grep -c . || true)"
	info "共 $count 个插件待下载"

	: > "$pkg/MANIFEST.tsv"
	printf 'name\trepo\tcommit\n' >> "$pkg/MANIFEST.tsv"

	local failed=0 idx=0
	while IFS= read -r repo; do
		[ -z "$repo" ] && continue
		local name="${repo##*/}"
		local dest="$pkg/bundles/$name"
		if [ -d "$dest" ]; then
			continue
		fi
		idx=$((idx + 1))
		printf '  [%-2s/%s] %s ... ' "$idx" "$count" "$repo"
		if git clone --depth 1 -q "https://github.com/$repo.git" "$dest" 2>/dev/null; then
			local sha
			sha="$(git -C "$dest" rev-parse --short HEAD 2>/dev/null || echo unknown)"
			printf '%s\t%s\t%s\n' "$name" "$repo" "$sha" >> "$pkg/MANIFEST.tsv"
			rm -rf "$dest/.git"
			echo "OK ($sha)"
		else
			printf '失败\n'
			warn "下载 $repo 失败，已跳过"
			failed=$((failed + 1))
		fi
	done <<EOF
$list
EOF

	# 3) fzf 二进制
	if [ -d "$pkg/bundles/fzf" ]; then
		info "下载 fzf 二进制..."
		fetch_fzf "$pkg/bin" || warn "fzf 二进制未打包，服务器上 <C-t>/<leader>g 需另行准备 fzf"
	fi

	# 4) 记录仓库版本，拷贝安装脚本
	local head
	head="$(git -C "$repo_root" rev-parse --short HEAD 2>/dev/null || echo unknown)"
	printf '%s\n' "$head" > "$pkg/VIM_INIT_COMMIT"
	cp "$SCRIPT_DIR/offline-install.sh" "$pkg/install.sh"
	chmod +x "$pkg/install.sh"

	# 5) 打包
	info "打包 -> $out"
	tar czf "$out" -C "$work" "$pkg_name"
	rm -rf "$work"

	local size
	size="$(du -h "$out" | awk '{print $1}')"
	echo
	info "完成: $out ($size)"
	info "拷贝到离线服务器后执行:"
	echo "    tar xzf $(basename "$out")"
	echo "    cd $pkg_name && bash install.sh"
	echo
	if [ "$failed" -gt 0 ]; then
		warn "有 $failed 个插件下载失败，请检查网络后重新执行 pack"
		return 1
	fi
	return 0
}

#------------------------------------------------------------------------------
# install：离线服务器上安装
#------------------------------------------------------------------------------
do_install() {
	local pkg="$SCRIPT_DIR"
	[ -d "$pkg/bundles" ] || die "当前目录不像离线包（找不到 bundles/）: $pkg"
	[ -d "$pkg/vim-init" ] || die "当前目录不像离线包（找不到 vim-init/）: $pkg"

	local vim_dir="${VIM_DIR:-$HOME/.vim}"
	local vimrc="${VIMRC:-$HOME/.vimrc}"
	local ts backup
	ts="$(date +%Y%m%d-%H%M%S)"
	backup="$vim_dir/.backup-$ts"

	info "安装目录: $vim_dir"
	info "配置文件: $vimrc"

	mkdir -p "$vim_dir/bundles"

	# 1) 备份并安装配置本体
	if [ -d "$vim_dir/vim-init" ]; then
		mkdir -p "$backup"
		mv "$vim_dir/vim-init" "$backup/vim-init"
		info "已备份旧配置 -> $backup/vim-init"
	fi
	mkdir -p "$vim_dir/vim-init"
	cp -a "$pkg/vim-init/." "$vim_dir/vim-init/"

	# 2) 备份并安装插件
	local n=0 old total
	total="$(find "$pkg/bundles" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
	local d name dest
	for d in "$pkg/bundles"/*/; do
		[ -d "$d" ] || continue
		name="$(basename "$d")"
		dest="$vim_dir/bundles/$name"
		if [ -e "$dest" ]; then
			mkdir -p "$backup/bundles"
			mv "$dest" "$backup/bundles/$name"
		fi
		cp -a "$d" "$dest"
		n=$((n + 1))
	done
	info "插件已安装: $n 个（清单见 $vim_dir/vim-init/README.md）"

	# 3) fzf 二进制
	local fzf_ok=0
	if [ -f "$pkg/bin/fzf" ]; then
		mkdir -p "$HOME/.local/bin"
		cp "$pkg/bin/fzf" "$HOME/.local/bin/fzf"
		chmod +x "$HOME/.local/bin/fzf"
		if [ -w /usr/local/bin ] 2>/dev/null; then
			cp "$pkg/bin/fzf" /usr/local/bin/fzf
			chmod +x /usr/local/bin/fzf
		fi
		fzf_ok=1
		case ":$PATH:" in
			*":$HOME/.local/bin:"*) ;;
			*)
				if [ ! -w /usr/local/bin ] 2>/dev/null; then
					warn "fzf 已装到 $HOME/.local/bin，但该目录不在 PATH 中"
					warn "请执行: echo 'export PATH=\$HOME/.local/bin:\$PATH' >> ~/.bashrc && source ~/.bashrc"
				fi
				;;
		esac
	else
		warn "离线包内没有 fzf 二进制，<C-t>/<leader>g/<leader>b 将不可用"
	fi

	# 4) 写 ~/.vimrc（保留原有内容为备份）
	local want
	if [ "$vim_dir" = "$HOME/.vim" ]; then
		want='source ~/.vim/vim-init/init.vim'
	else
		want="source $(printf '%s' "$vim_dir" | sed 's/ /\\ /g')/vim-init/init.vim"
	fi
	if [ -f "$vimrc" ] && ! grep -qF "$want" "$vimrc"; then
		mkdir -p "$backup"
		cp "$vimrc" "$backup/$(basename "$vimrc").bak"
		info "已备份原有 $(basename "$vimrc") -> $backup/$(basename "$vimrc").bak"
	fi
	if [ -f "$vimrc" ] && grep -qF "$want" "$vimrc"; then
		info "$(basename "$vimrc") 已包含 source 语句，保持不变"
	else
		printf '%s\n' "$want" > "$vimrc"
		info "已写入 $vimrc"
	fi

	# 5) 自检
	echo
	if ! have vim; then
		warn "系统里找不到 vim，跳过自检"
	else
		vim --version | head -1
		local log
		log="$(mktemp)"
		vim -u "$vimrc" -i NONE -n -V1"$log" -c 'qa!' >/dev/null 2>&1 || true
		if grep -qE 'E[0-9]+:' "$log"; then
			warn "启动时有报错，前几条:"
			grep -E 'E[0-9]+:' "$log" | head -5
			warn "完整日志: $log"
		else
			rm -f "$log"
			info "自检通过：Vim 加载配置无报错"
		fi
		if vim --version | grep -q '\+python3'; then
			info "Vim 带 +python3：Python omni 补全与 :Tb 可用"
		else
			warn "Vim 未编译 +python3：Python omni 补全（C-x C-o）与 :Tb 不可用，其余功能正常"
		fi
		if [ "$fzf_ok" = 1 ] && ! have fzf; then
			warn "fzf 不在 PATH 中，<C-t>/<leader>g/<leader>b 暂不可用，按上面提示补 PATH"
		fi
		if ! have rg; then
			warn "未找到 rg（ripgrep）：<leader>g 不可用，可把静态二进制放到 /usr/local/bin/"
		fi
	fi

	echo
	info "安装完成，开一个 vim 试试吧"
	if [ -d "$backup" ]; then
		info "旧文件备份在: $backup"
	fi
}

#------------------------------------------------------------------------------
# 入口
#------------------------------------------------------------------------------
mode="${1:-}"

if [ "$mode" = "pack" ]; then
	shift
	do_pack "${1:-}"
elif [ "$mode" = "install" ]; then
	shift
	do_install
elif [ "$mode" = "-h" ] || [ "$mode" = "--help" ] || [ "$mode" = "help" ]; then
	usage
elif [ -d "$SCRIPT_DIR/bundles" ] && [ -d "$SCRIPT_DIR/vim-init" ]; then
	# 直接运行离线包里的 install.sh
	do_install
else
	usage
	die "无法判断模式：请用 'pack' 或把脚本放在离线包根目录下运行"
fi
