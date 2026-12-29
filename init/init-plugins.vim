"======================================================================
"
" init-plugins.vim - 
"
" Created by skywind on 2018/05/31
" Last Modified: 2018/06/10 23:11
"
"======================================================================
" vim: set ts=4 sw=4 tw=78 noet :



"----------------------------------------------------------------------
" 默认情况下的分组，可以再前面覆盖之
"----------------------------------------------------------------------
if !exists('g:bundle_group')
	let g:bundle_group = ['basic']
	let g:bundle_group += ['filetypes']
	let g:bundle_group += ['echodoc']
	let g:bundle_group += ['airline']
	let g:bundle_group += ['enhanced']

	" let g:bundle_group += ['leaderf']
	" let g:bundle_group += ['textobj']
	" let g:bundle_group += ['tags']
endif


"----------------------------------------------------------------------
" 计算当前 vim-init 的子路径
"----------------------------------------------------------------------
let s:home = fnamemodify(resolve(expand('<sfile>:p')), ':h:h')

function! s:path(path)
	let path = expand(s:home . '/' . a:path )
	return substitute(path, '\\', '/', 'g')
endfunc


"----------------------------------------------------------------------
" 在 ~/.vim/bundles 下安装插件
"----------------------------------------------------------------------
call plug#begin(get(g:, 'bundle_home', '~/.vim/bundles'))


"----------------------------------------------------------------------
" 默认插件 
"----------------------------------------------------------------------

" 全文快速移动，<leader><leader>f{char} 即可触发
" Plug 'easymotion/vim-easymotion'

" 文件浏览器，代替 netrw
Plug 'justinmk/vim-dirvish'

" 表格对齐，使用命令 Tabularize
Plug 'godlygeek/tabular', { 'on': 'Tabularize' }

" Diff 增强，支持 histogram / patience 等更科学的 diff 算法
Plug 'chrisbra/vim-diff-enhanced'


"----------------------------------------------------------------------
" Dirvish 设置：自动排序并隐藏文件，同时定位到相关文件
" 这个排序函数可以将目录排在前面，文件排在后面，并且按照字母顺序排序
" 比默认的纯按照字母排序更友好点。
"----------------------------------------------------------------------
function! s:setup_dirvish()
	if &buftype != 'nofile' && &filetype != 'dirvish'
		return
	endif
	if has('nvim')
		return
	endif
	" 取得光标所在行的文本（当前选中的文件名）
	let text = getline('.')
	if ! get(g:, 'dirvish_hide_visible', 0)
		exec 'silent keeppatterns g@\v[\/]\.[^\/]+[\/]?$@d _'
	endif
	" 排序文件名
	exec 'sort ,^.*[\/],'
	let name = '^' . escape(text, '.*[]~\') . '[/*|@=|\\*]\=\%($\|\s\+\)'
	" 定位到之前光标处的文件
	call search(name, 'wc')
	noremap <silent><buffer> ~ :Dirvish ~<cr>
	noremap <buffer> % :e %
endfunc

augroup MyPluginSetup
	autocmd!
	autocmd FileType dirvish call s:setup_dirvish()
augroup END


"----------------------------------------------------------------------
" 基础插件
"----------------------------------------------------------------------
if index(g:bundle_group, 'basic') >= 0

	" 用于在侧边符号栏显示 git/svn 的 diff
	Plug 'mhinz/vim-signify'

	" 用于在侧边符号栏显示 marks（ma-mz 标记的字母），并支持按标记跳转
	Plug 'kshenoy/vim-signature'

	" signify 调优
	let g:signify_vcs_list = ['git', 'svn']
	let g:signify_sign_add               = '+'
	let g:signify_sign_delete            = '_'
	let g:signify_sign_delete_first_line = '‾'
	let g:signify_sign_change            = '~'
	let g:signify_sign_changedelete      = g:signify_sign_change

	" git 仓库使用 histogram 算法进行 diff
	let g:signify_vcs_cmds = {
			\ 'git': 'git diff --no-color --diff-algorithm=histogram --no-ext-diff -U0 -- %f',
			\}
endif


"----------------------------------------------------------------------
" 增强插件
"----------------------------------------------------------------------
if index(g:bundle_group, 'enhanced') >= 0

	" 快速文件搜索
	Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
	Plug 'junegunn/fzf.vim'

	" 配对括号和引号自动补全
	Plug 'Raimondi/delimitMate'
endif

"----------------------------------------------------------------------
" FZF, 文件、函数、变量等模糊匹配功能
"----------------------------------------------------------------------
" Initialize configuration dictionary
let g:fzf_vim = {}

" 1. 快速打开文件搜索（Ctrl-t）
nnoremap <silent> <C-t> :Files<CR>
" 2. 全局内容搜索（leader+g）
nnoremap <silent> <leader>g :Rg<CR>
" 3. 已打开文件快速切换（leader+b）
nnoremap <silent> <leader>b :Buffers<CR>

" Preview window on the right with 50% width
" CTRL-/ will toggle preview window.
let g:fzf_vim.preview_window = ['right,50%', 'ctrl-/']
let g:fzf_layout = { 'down': '40%' }
let g:fzf_preview_cmd = 'head -100 {}'

" vim 渲染优化
" 只在操作结束后一次性刷新界面，中间过程不刷屏
" 高速终端
set lazyredraw
set ttyfast

" 异步
let g:fzf_async = 1

" 工具函数：查找文件所在的Tab页，找到返回编号，未找到返回0
function! s:jump_to_existing_tab(filepath) abort
  let l:target_file = fnamemodify(a:filepath, ':p')
  for tabnr in range(1, tabpagenr('$'))
    " 修复点：拼接完整命令字符串
    execute 'tabnext ' . tabnr
    for winnr in range(1, winnr('$'))
      execute winnr . 'wincmd w'
      if fnamemodify(bufname('%'), ':p') ==# l:target_file
        return tabnr
      endif
    endfor
  endfor
  return 0
endfunction

" 智能打开函数：复用已有Tab或新建Tab
function! s:smart_tab_open(lines) abort
  for line in a:lines
    let l:parts = split(line, ':', 1)
    let l:file = l:parts[0]
    let l:line_num = len(l:parts) >= 2 ? l:parts[1] : ''

    let l:tabid = s:jump_to_existing_tab(l:file)
    if l:tabid > 0
      execute 'tabnext ' . l:tabid
      if !empty(l:line_num)
        execute l:line_num
      endif
    else
      execute 'tabedit ' . fnameescape(l:file)
      if !empty(l:line_num)
        execute l:line_num
      endif
    endif
  endfor
endfunction

let g:fzf_action = {
  \ 'enter': function('s:smart_tab_open'),
  \ 'ctrl-t': 'tab split',
  \ 'ctrl-s': 'split',
  \ 'ctrl-v': 'vsplit' }

" 解决 fzf 导致侧边栏消失
" fzf 关闭后自动刷新 vim-signify
" autocmd FileType fzf autocmd BufLeave <buffer> silent SignifyRefresh
" autocmd TabEnter * set signcolumn=yes number

"----------------------------------------------------------------------
" 自动生成 ctags/gtags，并提供自动索引功能
" 不在 git/svn 内的项目，需要在项目根目录 touch 一个空的 .root 文件
" 详细用法见：https://zhuanlan.zhihu.com/p/36279445
"----------------------------------------------------------------------
" if index(g:bundle_group, 'tags') >= 0
" 
" 	" 提供 ctags/gtags 后台数据库自动更新功能
" 	Plug 'ludovicchabant/vim-gutentags'
" 
" 	" 提供 GscopeFind 命令并自动处理好 gtags 数据库切换
" 	" 支持光标移动到符号名上：<leader>cg 查看定义，<leader>cs 查看引用
" 	Plug 'skywind3000/gutentags_plus'
" 
" 	" 设定项目目录标志：除了 .git/.svn 外，还有 .root 文件
" 	let g:gutentags_project_root = ['.root']
" 	let g:gutentags_ctags_tagfile = '.tags'
" 
" 	" 默认生成的数据文件集中到 ~/.cache/tags 避免污染项目目录，好清理
" 	let g:gutentags_cache_dir = expand('~/.cache/tags')
" 
" 	" 默认禁用自动生成
" 	let g:gutentags_modules = [] 
" 
" 	" 如果有 ctags 可执行就允许动态生成 ctags 文件
" 	if executable('ctags')
" 		let g:gutentags_modules += ['ctags']
" 	endif
" 
" 	" 如果有 gtags 可执行就允许动态生成 gtags 数据库
" 	if executable('gtags') && executable('gtags-cscope')
" 		let g:gutentags_modules += ['gtags_cscope']
" 	endif
" 
" 	" 设置 ctags 的参数
" 	let g:gutentags_ctags_extra_args = []
" 	let g:gutentags_ctags_extra_args = ['--fields=+niazS', '--extra=+q']
" 	let g:gutentags_ctags_extra_args += ['--c++-kinds=+px']
" 	let g:gutentags_ctags_extra_args += ['--c-kinds=+px']
" 
" 	" 使用 universal-ctags 的话需要下面这行，请反注释
" 	" let g:gutentags_ctags_extra_args += ['--output-format=e-ctags']
" 
" 	" 禁止 gutentags 自动链接 gtags 数据库
" 	let g:gutentags_auto_add_gtags_cscope = 0
" endif


"----------------------------------------------------------------------
" 文本对象：textobj 全家桶
"----------------------------------------------------------------------
" if index(g:bundle_group, 'textobj') >= 0
" 
" 	" 基础插件：提供让用户方便的自定义文本对象的接口
" 	Plug 'kana/vim-textobj-user'
" 
" 	" indent 文本对象：ii/ai 表示当前缩进，vii 选中当缩进，cii 改写缩进
" 	Plug 'kana/vim-textobj-indent'
" 
" 	" 语法文本对象：iy/ay 基于语法的文本对象
" 	Plug 'kana/vim-textobj-syntax'
" 
" 	" 函数文本对象：if/af 支持 c/c++/vim/java
" 	Plug 'kana/vim-textobj-function', { 'for':['c', 'cpp', 'vim', 'java'] }
" 
" 	" 参数文本对象：i,/a, 包括参数或者列表元素
" 	Plug 'sgur/vim-textobj-parameter'
" 
" 	" 提供 python 相关文本对象，if/af 表示函数，ic/ac 表示类
" 	Plug 'bps/vim-textobj-python', {'for': 'python'}
" 
" 	" 提供 uri/url 的文本对象，iu/au 表示
" 	Plug 'jceb/vim-textobj-uri'
" endif


"----------------------------------------------------------------------
" 文件类型扩展
"----------------------------------------------------------------------
if index(g:bundle_group, 'filetypes') >= 0

	" python 语法文件增强
	Plug 'vim-python/python-syntax', { 'for': ['python'] }
endif


"----------------------------------------------------------------------
" airline
"----------------------------------------------------------------------
if index(g:bundle_group, 'airline') >= 0
	Plug 'vim-airline/vim-airline'
	Plug 'vim-airline/vim-airline-themes'
	let g:airline_left_sep = ''
	let g:airline_left_alt_sep = ''
	let g:airline_right_sep = ''
	let g:airline_right_alt_sep = ''
	let g:airline_powerline_fonts = 0
	let g:airline_exclude_preview = 1
	let g:airline_section_b = '%n'
	let g:airline_theme='deus'
	let g:airline#extensions#branch#enabled = 0
	let g:airline#extensions#syntastic#enabled = 0
	let g:airline#extensions#fugitiveline#enabled = 0
	let g:airline#extensions#csv#enabled = 0
	let g:airline#extensions#vimagit#enabled = 0
endif


"----------------------------------------------------------------------
" echodoc：搭配 YCM/deoplete 在底部显示函数参数
"----------------------------------------------------------------------
if index(g:bundle_group, 'echodoc') >= 0
	Plug 'Shougo/echodoc.vim'
	set noshowmode
	let g:echodoc#enable_at_startup = 1
endif


"----------------------------------------------------------------------
" LeaderF：CtrlP / FZF 的超级代替者，文件模糊匹配，tags/函数名 选择
"----------------------------------------------------------------------
" if index(g:bundle_group, 'leaderf') >= 0
" 	" 如果 vim 支持 python 则启用  Leaderf
" 	if has('python') || has('python3')
" 		Plug 'Yggdroot/LeaderF'
" 
" 		" CTRL+p 打开文件模糊匹配
" 		let g:Lf_ShortcutF = '<c-p>'
" 
" 		" ALT+n 打开 buffer 模糊匹配
" 		let g:Lf_ShortcutB = '<m-n>'
" 
" 		" CTRL+n 打开最近使用的文件 MRU，进行模糊匹配
" 		noremap <c-n> :LeaderfMru<cr>
" 
" 		" ALT+p 打开函数列表，按 i 进入模糊匹配，ESC 退出
" 		noremap <m-p> :LeaderfFunction!<cr>
" 
" 		" ALT+SHIFT+p 打开 tag 列表，i 进入模糊匹配，ESC退出
" 		noremap <m-P> :LeaderfBufTag!<cr>
" 
" 		" ALT+n 打开 buffer 列表进行模糊匹配
" 		noremap <m-n> :LeaderfBuffer<cr>
" 
" 		" ALT+m 全局 tags 模糊匹配
" 		noremap <m-m> :LeaderfTag<cr>
" 
" 		" 最大历史文件保存 2048 个
" 		let g:Lf_MruMaxFiles = 2048
" 
" 		" ui 定制
" 		let g:Lf_StlSeparator = { 'left': '', 'right': '', 'font': '' }
" 
" 		" 如何识别项目目录，从当前文件目录向父目录递归知道碰到下面的文件/目录
" 		let g:Lf_RootMarkers = ['.project', '.root', '.svn', '.git']
" 		let g:Lf_WorkingDirectoryMode = 'Ac'
" 		let g:Lf_WindowHeight = 0.30
" 		let g:Lf_CacheDirectory = expand('~/.vim/cache')
" 
" 		" 显示绝对路径
" 		let g:Lf_ShowRelativePath = 0
" 
" 		" 隐藏帮助
" 		let g:Lf_HideHelp = 1
" 
" 		" 模糊匹配忽略扩展名
" 		let g:Lf_WildIgnore = {
" 					\ 'dir': ['.svn','.git','.hg'],
" 					\ 'file': ['*.sw?','~$*','*.bak','*.exe','*.o','*.so','*.py[co]']
" 					\ }
" 
" 		" MRU 文件忽略扩展名
" 		let g:Lf_MruFileExclude = ['*.so', '*.exe', '*.py[co]', '*.sw?', '~$*', '*.bak', '*.tmp', '*.dll']
" 		let g:Lf_StlColorscheme = 'powerline'
" 
" 		" 禁用 function/buftag 的预览功能，可以手动用 p 预览
" 		let g:Lf_PreviewResult = {'Function':0, 'BufTag':0}
" 
" 		" 使用 ESC 键可以直接退出 leaderf 的 normal 模式
" 		let g:Lf_NormalMap = {
" 				\ "File":   [["<ESC>", ':exec g:Lf_py "fileExplManager.quit()"<CR>']],
" 				\ "Buffer": [["<ESC>", ':exec g:Lf_py "bufExplManager.quit()"<cr>']],
" 				\ "Mru": [["<ESC>", ':exec g:Lf_py "mruExplManager.quit()"<cr>']],
" 				\ "Tag": [["<ESC>", ':exec g:Lf_py "tagExplManager.quit()"<cr>']],
" 				\ "BufTag": [["<ESC>", ':exec g:Lf_py "bufTagExplManager.quit()"<cr>']],
" 				\ "Function": [["<ESC>", ':exec g:Lf_py "functionExplManager.quit()"<cr>']],
" 				\ }
" 
" 	else
" 		" 不支持 python ，使用 CtrlP 代替
" 		Plug 'ctrlpvim/ctrlp.vim'
" 
" 		" 显示函数列表的扩展插件
" 		Plug 'tacahiroy/ctrlp-funky'
" 
" 		" 忽略默认键位
" 		let g:ctrlp_map = ''
" 
" 		" 模糊匹配忽略
" 		let g:ctrlp_custom_ignore = {
" 		  \ 'dir':  '\v[\/]\.(git|hg|svn)$',
" 		  \ 'file': '\v\.(exe|so|dll|mp3|wav|sdf|suo|mht)$',
" 		  \ 'link': 'some_bad_symbolic_links',
" 		  \ }
" 
" 		" 项目标志
" 		let g:ctrlp_root_markers = ['.project', '.root', '.svn', '.git']
" 		let g:ctrlp_working_path = 0
" 
" 		" CTRL+p 打开文件模糊匹配
" 		noremap <c-p> :CtrlP<cr>
" 
" 		" CTRL+n 打开最近访问过的文件的匹配
" 		noremap <c-n> :CtrlPMRUFiles<cr>
" 
" 		" ALT+p 显示当前文件的函数列表
" 		noremap <m-p> :CtrlPFunky<cr>
" 
" 		" ALT+n 匹配 buffer
" 		noremap <m-n> :CtrlPBuffer<cr>
" 	endif
" endif

"----------------------------------------------------------------------
" my plugins
"----------------------------------------------------------------------
Plug 'Starrynightzyq/automatic-verilog'
Plug 'vim-scripts/AutoComplPop'       "自动补全窗口弹出
"" Plug 'vim-syntastic/syntastic'        "语法检查
Plug 'preservim/nerdcommenter'        "自动注释
Plug 'tpope/vim-surround'             "surround
"" Plug 'ludovicchabant/vim-gutentags'   "auto catgs
"" Plug 'davidhalter/jedi-vim'           "自动补全 python
Plug 'junegunn/vim-easy-align'          "verilog align
Plug 'dhruvasagar/vim-table-mode'       "automatic table creator, \tm
Plug 'Yggdroot/indentLine'    "display thin vertical lines


" 注释的时候自动加个空格, 强迫症必配
let g:NERDSpaceDelims = 1
" Python 的内置注释符是 '# '（自带一个尾随空格），再叠加 NERDSpaceDelims 会变成
" 两个空格。此前用 g:NERDAltDelims_python = 1 规避，但 nerdcommenter 每次注释都会
" 在 SetUp() 里重置分隔符，而 b:NERDCommenterFirstInit 只在缓冲区首次注释时清除，
" 导致从第二次注释开始又退回 '# '（双空格）。改用官方的 g:NERDCustomDelimiters
" 把 Python 的 left 覆盖成 '#'，由 NERDSpaceDelims 统一补一个空格。
if !exists('g:NERDCustomDelimiters')
	let g:NERDCustomDelimiters = {}
endif
let g:NERDCustomDelimiters['python'] = {'left': '#'}

" indentLine, 显示缩进对齐线
let g:indentLine_enabled = 1
let g:indentLine_defaultGroup = 'SpecialKey'
let g:indentLine_char_list = ['|', '¦', '┆', '┊']

" "语法检查插件配置
" set statusline+=%#warningmsg#
" set statusline+=%{SyntasticStatuslineFlag()}
" set statusline+=%*
" 
" "显示消息气泡
" let g:syntastic_enable_balloons = 1
" 
" "
" let g:syntastic_always_populate_loc_list = 1
" 
" "不自动进行代码检查
" let g:syntastic_auto_loc_list = 1
" let g:syntastic_check_on_open = 0
" let g:syntastic_check_on_wq = 0
" let g:syntastic_mode_map = {
"         \ "mode": "passive",
"         \ "active_filetypes": [""],
"         \ "passive_filetypes": ["verilog"] }
" 
" " 设置linter为iverilog,这里需要在系统变量PATH中添加iverilog的位置，这样shell才能识别iverilog指令
" let g:syntastic_verilog_checkers = ['iverilog']
" 
" nnoremap check :SyntasticCheck<CR>

" =============================================================
"                        成对标签设置
" =============================================================
source $VIMRUNTIME/macros/matchit.vim

let b:match_ignorecase=0
let b:match_words=
  \ '\<begin\>:\<end\>,' .
  \ '\<if\>:\<else\>,' .
  \ '\<module\>:\<endmodule\>,' .
  \ '\<class\>:\<endclass\>,' .
  \ '\<program\>:\<endprogram\>,' .
  \ '\<clocking\>:\<endclocking\>,' .
  \ '\<property\>:\<endproperty\>,' .
  \ '\<sequence\>:\<endsequence\>,' .
  \ '\<package\>:\<endpackage\>,' .
  \ '\<covergroup\>:\<endgroup\>,' .
  \ '\<primitive\>:\<endprimitive\>,' .
  \ '\<specify\>:\<endspecify\>,' .
  \ '\<generate\>:\<endgenerate\>,' .
  \ '\<interface\>:\<endinterface\>,' .
  \ '\<function\>:\<endfunction\>,' .
  \ '\<task\>:\<endtask\>,' .
  \ '\<for\>:\<endfor\>,' .
  \ '\<while\>:\<endwhile\>,' .
  \ '\<specify\>:\<endspecify\>,' .
  \ '\<generate\>:\<endgenerate\>,' .
  \ '\<case\>\|\<casex\>\|\<casez\>:\<endcase\>,' .
  \ '\<fork\>:\<join\>\|\<join_any\>\|\<join_none\>,' .
  \ '`ifdef\>:`else\>:`endif\>,'

" " ludovicchabant/vim-gutentags
" " gutentags搜索工程目录的标志，碰到这些文件/目录名就停止向上一级目录递归 "
" let g:gutentags_project_root = ['.root', '.svn', '.git', '.project']
" 
" " 所生成的数据文件的名称 "
" let g:gutentags_ctags_tagfile = '.tags'
" 
" " 将自动生成的 tags 文件全部放入 ~/.cache/tags 目录中，避免污染工程目录 "
" let s:vim_tags = expand('~/.cache/tags')
" let g:gutentags_cache_dir = s:vim_tags
" " 检测 ~/.cache/tags 不存在就新建 "
" if !isdirectory(s:vim_tags)
"    silent! call mkdir(s:vim_tags, 'p')
" endif
" 
" " 配置 ctags 的参数 "
" let g:gutentags_ctags_extra_args = ['--fields=+niazS', '--extra=+q']
" let g:gutentags_ctags_extra_args += ['--c++-kinds=+pxI']
" let g:gutentags_ctags_extra_args += ['--c-kinds=+px']

"----------------------------------------------------------------------
" 结束插件安装
"----------------------------------------------------------------------
call plug#end()


"----------------------------------------------------------------------
" 补全行为设置（配合 AutoComplPop 与 Vim 内建补全）
" 说明：原 YouCompleteMe 配置已移除，YCM 要求 Vim 8.1+ 且需手工编译，
"       与当前 Vim 8.0.1763 及离线环境不匹配
"----------------------------------------------------------------------
" 弹出菜单；只有一项时也弹出；不自动选中第一项（避免误插入）
set completeopt=menu,menuone,noselect
