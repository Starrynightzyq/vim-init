"======================================================================
"
" init-keymaps.vim - 按键设置，按你喜欢更改
"
"   - 快速移动
"   - 标签切换
"   - 窗口切换
"   - 终端支持
"   - 编译运行
"   - 符号搜索
"
" Created by skywind on 2018/05/30
" Last Modified: 2018/05/30 17:59:31
"
"======================================================================
" vim: set ts=4 sw=4 tw=78 noet :


"----------------------------------------------------------------------
" INSERT 模式下使用 EMACS 键位
"----------------------------------------------------------------------
inoremap <c-a> <home>
inoremap <c-e> <end>
inoremap <c-d> <del>
inoremap <c-_> <c-k>


"----------------------------------------------------------------------
" 设置 CTRL+HJKL 移动光标（INSERT 模式偶尔需要移动的方便些）
" 使用 SecureCRT/XShell 等终端软件需设置：Backspace sends delete
" 详见：http://www.skywind.me/blog/archives/2021
"----------------------------------------------------------------------
noremap <C-h> <left>
noremap <C-j> <down>
noremap <C-k> <up>
noremap <C-l> <right>
inoremap <C-h> <left>
inoremap <C-j> <down>
inoremap <C-k> <up>
inoremap <C-l> <right>


"----------------------------------------------------------------------
" 命令模式的快速移动
"----------------------------------------------------------------------
cnoremap <c-h> <left>
cnoremap <c-j> <down>
cnoremap <c-k> <up>
cnoremap <c-l> <right>
cnoremap <c-a> <home>
cnoremap <c-e> <end>
cnoremap <c-f> <c-d>
cnoremap <c-b> <left>
cnoremap <c-d> <del>
cnoremap <c-_> <c-k>


"----------------------------------------------------------------------
" <leader>+数字键 切换tab
"----------------------------------------------------------------------
noremap <silent><leader>1 1gt<cr>
noremap <silent><leader>2 2gt<cr>
noremap <silent><leader>3 3gt<cr>
noremap <silent><leader>4 4gt<cr>
noremap <silent><leader>5 5gt<cr>
noremap <silent><leader>6 6gt<cr>
noremap <silent><leader>7 7gt<cr>
noremap <silent><leader>8 8gt<cr>
noremap <silent><leader>9 9gt<cr>
noremap <silent><leader>0 10gt<cr>


"----------------------------------------------------------------------
" ALT+N 切换 tab
"----------------------------------------------------------------------
noremap <silent><m-1> :tabn 1<cr>
noremap <silent><m-2> :tabn 2<cr>
noremap <silent><m-3> :tabn 3<cr>
noremap <silent><m-4> :tabn 4<cr>
noremap <silent><m-5> :tabn 5<cr>
noremap <silent><m-6> :tabn 6<cr>
noremap <silent><m-7> :tabn 7<cr>
noremap <silent><m-8> :tabn 8<cr>
noremap <silent><m-9> :tabn 9<cr>
noremap <silent><m-0> :tabn 10<cr>
inoremap <silent><m-1> <ESC>:tabn 1<cr>
inoremap <silent><m-2> <ESC>:tabn 2<cr>
inoremap <silent><m-3> <ESC>:tabn 3<cr>
inoremap <silent><m-4> <ESC>:tabn 4<cr>
inoremap <silent><m-5> <ESC>:tabn 5<cr>
inoremap <silent><m-6> <ESC>:tabn 6<cr>
inoremap <silent><m-7> <ESC>:tabn 7<cr>
inoremap <silent><m-8> <ESC>:tabn 8<cr>
inoremap <silent><m-9> <ESC>:tabn 9<cr>
inoremap <silent><m-0> <ESC>:tabn 10<cr>


" MacVim 允许 CMD+数字键快速切换标签
if has("gui_macvim")
	set macmeta
	noremap <silent><d-1> :tabn 1<cr>
	noremap <silent><d-2> :tabn 2<cr>
	noremap <silent><d-3> :tabn 3<cr>
	noremap <silent><d-4> :tabn 4<cr>
	noremap <silent><d-5> :tabn 5<cr>
	noremap <silent><d-6> :tabn 6<cr>
	noremap <silent><d-7> :tabn 7<cr>
	noremap <silent><d-8> :tabn 8<cr>
	noremap <silent><d-9> :tabn 9<cr>
	noremap <silent><d-0> :tabn 10<cr>
	inoremap <silent><d-1> <ESC>:tabn 1<cr>
	inoremap <silent><d-2> <ESC>:tabn 2<cr>
	inoremap <silent><d-3> <ESC>:tabn 3<cr>
	inoremap <silent><d-4> <ESC>:tabn 4<cr>
	inoremap <silent><d-5> <ESC>:tabn 5<cr>
	inoremap <silent><d-6> <ESC>:tabn 6<cr>
	inoremap <silent><d-7> <ESC>:tabn 7<cr>
	inoremap <silent><d-8> <ESC>:tabn 8<cr>
	inoremap <silent><d-9> <ESC>:tabn 9<cr>
	inoremap <silent><d-0> <ESC>:tabn 10<cr>
endif



"----------------------------------------------------------------------
" 缓存：插件 unimpaired 中定义了 [b, ]b 来切换缓存
"----------------------------------------------------------------------
noremap <silent> <leader>bn :bn<cr>
noremap <silent> <leader>bp :bp<cr>


"----------------------------------------------------------------------
" TAB：创建，关闭，上一个，下一个，左移，右移
" 其实还可以用原生的 CTRL+PageUp, CTRL+PageDown 来切换标签
"----------------------------------------------------------------------

noremap <silent> <leader>tc :tabnew<cr>
noremap <silent> <leader>tq :tabclose<cr>
noremap <silent> <leader>tn :tabnext<cr>
noremap <silent> <leader>tp :tabprev<cr>
noremap <silent> <leader>to :tabonly<cr>


" 左移 tab
function! Tab_MoveLeft()
	let l:tabnr = tabpagenr() - 2
	if l:tabnr >= 0
		exec 'tabmove '.l:tabnr
	endif
endfunc

" 右移 tab
function! Tab_MoveRight()
	let l:tabnr = tabpagenr() + 1
	if l:tabnr <= tabpagenr('$')
		exec 'tabmove '.l:tabnr
	endif
endfunc

noremap <silent><leader>tl :call Tab_MoveLeft()<cr>
noremap <silent><leader>tr :call Tab_MoveRight()<cr>
noremap <silent><m-left> :call Tab_MoveLeft()<cr>
noremap <silent><m-right> :call Tab_MoveRight()<cr>


"----------------------------------------------------------------------
" ALT 键移动增强
"----------------------------------------------------------------------

" ALT+h/l 快速左右按单词移动（正常模式+插入模式）
noremap <m-h> b
noremap <m-l> w
inoremap <m-h> <c-left>
inoremap <m-l> <c-right>

" ALT+j/k 逻辑跳转下一行/上一行（按 wrap 逻辑换行进行跳转） 
noremap <m-j> gj
noremap <m-k> gk
inoremap <m-j> <c-\><c-o>gj
inoremap <m-k> <c-\><c-o>gk

" 命令模式下的相同快捷
cnoremap <m-h> <c-left>
cnoremap <m-l> <c-right>

" ALT+y 删除到行末
noremap <m-y> d$
inoremap <m-y> <c-\><c-o>d$


"----------------------------------------------------------------------
" 窗口切换：ALT+SHIFT+hjkl
" 传统的 CTRL+hjkl 移动窗口不适用于 vim 8.1 的终端模式，CTRL+hjkl 在
" bash/zsh 及带文本界面的程序中都是重要键位需要保留，不能 tnoremap 的
"----------------------------------------------------------------------
noremap <m-H> <c-w>h
noremap <m-L> <c-w>l
noremap <m-J> <c-w>j
noremap <m-K> <c-w>k
inoremap <m-H> <esc><c-w>h
inoremap <m-L> <esc><c-w>l
inoremap <m-J> <esc><c-w>j
inoremap <m-K> <esc><c-w>k

if has('terminal') && exists(':terminal') == 2 && has('patch-8.1.1')
	" vim 8.1 支持 termwinkey ，不需要把 terminal 切换成 normal 模式
	" 设置 termwinkey 为 CTRL 加减号（GVIM），有些终端下是 CTRL+?
	" 后面四个键位是搭配 termwinkey 的，如果 termwinkey 更改，也要改
	set termwinkey=<c-_>
	tnoremap <m-H> <c-_>h
	tnoremap <m-L> <c-_>l
	tnoremap <m-J> <c-_>j
	tnoremap <m-K> <c-_>k
	tnoremap <m-q> <c-\><c-n>
elseif has('nvim')
	" neovim 没有 termwinkey 支持，必须把 terminal 切换回 normal 模式
	tnoremap <m-H> <c-\><c-n><c-w>h
	tnoremap <m-L> <c-\><c-n><c-w>l
	tnoremap <m-J> <c-\><c-n><c-w>j
	tnoremap <m-K> <c-\><c-n><c-w>k
	tnoremap <m-q> <c-\><c-n>
endif

"----------------------------------------------------------------------
" verilog automatic
"----------------------------------------------------------------------
" ----------------------端口/变量声明--------------------------
"选中单词声明为wire
:map <leader>dw ebmsd^:.s/^ *\([a-zA-Z][a-zA-Z0-9_]*\).*$/wire \1;/<cr><F8>e*N`sj

"选中单词声明为reg
:map <leader>dr ebmsd^:.s/^ *\([a-zA-Z][a-zA-Z0-9_]*\).*$/reg \1;/<cr><F8>e*N`sj

"选中单词声明为input
:map <leader>i ebmsd^:.s/^ *\([a-zA-Z][a-zA-Z0-9_]*\).*$/        input   \1,/<cr><F7>e*N`sj

"选中单词声明为output wire
:map <leader>ow ebmsd^:.s/^ *\([a-zA-Z][a-zA-Z0-9_]*\).*$/        output  wire    \1,/<cr><F7>bb*N`sj

"选中单词声明为output reg
:map <leader>dor ebmsd^:.s/^ *\([a-zA-Z][a-zA-Z0-9_]*\).*$/        output  reg     \1,/<cr><F7>bb*N`sj

" ------------------------对齐格式---------------------------
"调整格式以便对齐（例化后的）
:map <F6> :s/^ *\./        ./<cr>^f(i                              <ESC>f)i                               <ESC>^24ldw24ldwa  <ESC>hdwj
"调整module定义中的变量，逗号和注释的位置
:map <F7> 0f,bi                          <ESC>^24ldwf,i                                 <ESC>^48ldwa        <ESC>dw^j
"调整reg，wire所在行的变量，逗号和注释的位置
:map <F8> 0f;bi                                <ESC>032ldwf;i                                    <ESC>064ldwa        <ESC>dw^j
"调整module定义中的逗号和注释的位置（定义中不包含input、output时使用）
:map <F9> 0f,i                                                    <ESC>056ldwa        <ESC>dw<ESC>^j

"----------------------------------------------------------------------
"快速注释
:nmap <C-c> <ESC><leader>c<space><CR>a
:vmap <C-c> <leader>cl<CR>
let t:RtlTreeVlogDefine = 0
map <F5> :RtlTree<CR>

" "----------------------------------------------------------------------
" " 编译运行 C/C++ 项目
" " 详细见：http://www.skywind.me/blog/archives/2084
" "----------------------------------------------------------------------
" 
" " 自动打开 quickfix window ，高度为 6
" let g:asyncrun_open = 6
" 
" " 任务结束时候响铃提醒
" let g:asyncrun_bell = 1
" 
" " 设置 F10 打开/关闭 Quickfix 窗口
" nnoremap <F10> :call asyncrun#quickfix_toggle(6)<cr>
" 
" " F9 编译 C/C++ 文件
" nnoremap <silent> <F9> :AsyncRun gcc -Wall -O2 "$(VIM_FILEPATH)" -o "$(VIM_FILEDIR)/$(VIM_FILENOEXT)" <cr>
" 
" " F5 运行文件
" nnoremap <silent> <F5> :call ExecuteFile()<cr>
" 
" " F7 编译项目
" nnoremap <silent> <F7> :AsyncRun -cwd=<root> make <cr>
" 
" " F8 运行项目
" nnoremap <silent> <F8> :AsyncRun -cwd=<root> -raw make run <cr>
" 
" " F6 测试项目
" nnoremap <silent> <F6> :AsyncRun -cwd=<root> -raw make test <cr>
" 
" " 更新 cmake
" nnoremap <silent> <F4> :AsyncRun -cwd=<root> cmake . <cr>
" 
" " Windows 下支持直接打开新 cmd 窗口运行
" if has('win32') || has('win64')
" 	nnoremap <silent> <F8> :AsyncRun -cwd=<root> -mode=4 make run <cr>
" endif
" 
" 
" "----------------------------------------------------------------------
" " F5 运行当前文件：根据文件类型判断方法，并且输出到 quickfix 窗口
" "----------------------------------------------------------------------
" function! ExecuteFile()
" 	let cmd = ''
" 	if index(['c', 'cpp', 'rs', 'go'], &ft) >= 0
" 		" native 语言，把当前文件名去掉扩展名后作为可执行运行
" 		" 写全路径名是因为后面 -cwd=? 会改变运行时的当前路径，所以写全路径
" 		" 加双引号是为了避免路径中包含空格
" 		let cmd = '"$(VIM_FILEDIR)/$(VIM_FILENOEXT)"'
" 	elseif &ft == 'python'
" 		let $PYTHONUNBUFFERED=1 " 关闭 python 缓存，实时看到输出
" 		let cmd = 'python "$(VIM_FILEPATH)"'
" 	elseif &ft == 'javascript'
" 		let cmd = 'node "$(VIM_FILEPATH)"'
" 	elseif &ft == 'perl'
" 		let cmd = 'perl "$(VIM_FILEPATH)"'
" 	elseif &ft == 'ruby'
" 		let cmd = 'ruby "$(VIM_FILEPATH)"'
" 	elseif &ft == 'php'
" 		let cmd = 'php "$(VIM_FILEPATH)"'
" 	elseif &ft == 'lua'
" 		let cmd = 'lua "$(VIM_FILEPATH)"'
" 	elseif &ft == 'zsh'
" 		let cmd = 'zsh "$(VIM_FILEPATH)"'
" 	elseif &ft == 'ps1'
" 		let cmd = 'powershell -file "$(VIM_FILEPATH)"'
" 	elseif &ft == 'vbs'
" 		let cmd = 'cscript -nologo "$(VIM_FILEPATH)"'
" 	elseif &ft == 'sh'
" 		let cmd = 'bash "$(VIM_FILEPATH)"'
" 	else
" 		return
" 	endif
" 	" Windows 下打开新的窗口 (-mode=4) 运行程序，其他系统在 quickfix 运行
" 	" -raw: 输出内容直接显示到 quickfix window 不匹配 errorformat
" 	" -save=2: 保存所有改动过的文件
" 	" -cwd=$(VIM_FILEDIR): 运行初始化目录为文件所在目录
" 	if has('win32') || has('win64')
" 		exec 'AsyncRun -cwd=$(VIM_FILEDIR) -raw -save=2 -mode=4 '. cmd
" 	else
" 		exec 'AsyncRun -cwd=$(VIM_FILEDIR) -raw -save=2 -mode=0 '. cmd
" 	endif
" endfunc
" 
" 
" 
" "----------------------------------------------------------------------
" " F2 在项目目录下 Grep 光标下单词，默认 C/C++/Py/Js ，扩展名自己扩充
" " 支持 rg/grep/findstr ，其他类型可以自己扩充
" " 不是在当前目录 grep，而是会去到当前文件所属的项目目录 project root
" " 下面进行 grep，这样能方便的对相关项目进行搜索
" "----------------------------------------------------------------------
" if executable('rg')
" 	noremap <silent><F2> :AsyncRun! -cwd=<root> rg -n --no-heading 
" 				\ --color never -g *.h -g *.c* -g *.py -g *.js -g *.vim 
" 				\ <C-R><C-W> "<root>" <cr>
" elseif has('win32') || has('win64')
" 	noremap <silent><F2> :AsyncRun! -cwd=<root> findstr /n /s /C:"<C-R><C-W>" 
" 				\ "\%CD\%\*.h" "\%CD\%\*.c*" "\%CD\%\*.py" "\%CD\%\*.js"
" 				\ "\%CD\%\*.vim"
" 				\ <cr>
" else
" 	noremap <silent><F2> :AsyncRun! -cwd=<root> grep -n -s -R <C-R><C-W> 
" 				\ --include='*.h' --include='*.c*' --include='*.py' 
" 				\ --include='*.js' --include='*.vim'
" 				\ '<root>' <cr>
" endif

" table contents are aligned and separated by 1 space
" Ctrl+V
" :Tabspace

"----------------------------------------------------------------------
" verilog format
"----------------------------------------------------------------------
command! -range -nargs=0 Vdfmt call FormatVerilogSignalDeclaration(<line1>, <line2>)

" 把一行拆成 [代码, 注释]：注释保留原文（含开头的 //），代码去掉尾部空白；
" 没有注释时注释部分返回空串
function! s:VdfmtSplit(line) abort
    let idx = stridx(a:line, '//')
    if idx < 0
        return [a:line, '']
    elseif idx == 0
        return ['', a:line]
    endif
    return [substitute(a:line[: idx - 1], '\s\+$', '', ''), a:line[idx :]]
endfunction

" 是否是 Vdfmt 要整理的信号声明行
function! s:VdfmtIsDecl(code) abort
    return a:code =~# '^\s*\%(wire\|reg\|logic\|input\|output\|inout\)\>'
endfunction

function! s:VdfmtPadTo(text, col, ...) abort
    " 把 a:text 用空格补齐到第 a:col 列，返回补齐后的前缀
    " 若已经达到或超过目标列，至少保留 a:1 个空格（默认 1）
    let min_gap = a:0 ? a:1 : 1
    let gap = a:col - 1 - strdisplaywidth(a:text)
    return a:text . repeat(' ', gap < min_gap ? min_gap : gap)
endfunction

function! FormatVerilogSignalDeclaration(...) abort
    " 要处理的行范围：优先用 :Vdfmt 带进来的 range，没有则退回 visual 标记
    if a:0 >= 2
        let start = a:1
        let end = a:2
    else
        let start = getpos("'<")[1]
        let end = getpos("'>")[1]
    endif
    if start > end
        let [start, end] = [end, start]
    endif
    if start < 1 || end < 1
        return
    endif

    " 缩进宽度跟随全局配置（默认 4 空格，见 init-tabsize.vim 的 g:verilog_indent_width）
    let indent = repeat(' ', get(g:, 'verilog_indent_width', 4))
    if empty(indent)
        let indent = '    '
    endif

    let lines = getline(start, end)
    let newlines = copy(lines)
    let items = []

    " 逐行拆出注释：后续的规范化与对齐只作用于代码部分，
    " 注释里的 , ; [ ] 以及 wire/reg 等字样不会被当成代码处理
    for i in range(len(lines))
        let [code, comment] = s:VdfmtSplit(lines[i])
        if !s:VdfmtIsDecl(code)
            continue
        endif

        " 步骤1：行首缩进统一为 indent 个空格
        let code = substitute(code,
                    \ '^\s*\(wire\|reg\|logic\|input\|output\|inout\)', indent . '\1', '')

        " 步骤2：去掉 [ ] 内部的空格
        let code = substitute(code, '\[\(\%(\]\@!.\)*\)\]',
                    \ '\=printf("[%s]", substitute(submatch(1), " ", "", "g"))', 'g')

        " 步骤3：拆出结尾的 ; 或 ,
        let delim = ''
        if code =~ '[,;]$'
            let delim = code[-1:]
            let code = substitute(code[:-2], '\s\+$', '', '')
        endif

        " 一行里写了多个声明（如 input wire a, b,）、带内联赋值（wire x = ...;）
        " 或空行：不参与对齐，保持原样
        if code =~ ',' || code =~ '=' || code =~ '/\*' || code =~ '^\s*$'
            continue
        endif

        let trimmed = substitute(code, '^\s\+', '', '')

        " 拆出尾部的数组维度（如 mem [0:255]、mem [0:15][0:7]），
        " 它们跟在信号名后面输出，不当作名字的一部分参与列对齐
        let dims = ''
        while trimmed =~ '\[\%([^]]*\)\]$'
            let m = matchlist(trimmed, '^\(.*\S\)\s*\(\[\%([^]]*\)\]\)$')
            if empty(m)
                break
            endif
            let dims = m[2] . dims
            let trimmed = substitute(m[1], '\s\+$', '', '')
        endwhile

        let tokens = split(trimmed)
        if len(tokens) < 2
            continue
        endif

        let name = tokens[-1]
        let prefix = substitute(trimmed[0 : strlen(trimmed) - strlen(name) - 1], '\s\+$', '', '')
        if prefix ==# ''
            continue
        endif

        " 步骤4：拆出类型/方向部分与位宽部分（位宽从第一个 [ 开始）
        let bidx = stridx(prefix, '[')
        if bidx >= 0
            let base = substitute(prefix[: bidx - 1], '\s\+$', '', '')
            let width = prefix[bidx :]
        else
            let base = prefix
            let width = ''
        endif

        " 方向关键字与线网类型之间的空格归一化，使 wire/reg/logic 落在同一列
        let base = substitute(base, '^input\s\+', 'input  ', '')
        let base = substitute(base, '^inout\s\+', 'inout  ', '')
        let base = substitute(base, '^output\s\+', 'output ', '')

        call add(items, {'idx': i, 'base': base, 'width': width, 'name': name,
                    \ 'dims': dims, 'delim': delim, 'comment': comment})
    endfor

    if empty(items)
        return
    endif

    " 步骤5：固定列对齐：缩进（默认 4 空格）、位宽 17 列、端口名 41 列、
    " 信号名后的 , / ; 对齐到 79 列、注释对齐到 81 列
    for it in items
        let line = s:VdfmtPadTo(indent . it.base, 17)
        if it.width != ''
            let line .= it.width
        endif
        let line = s:VdfmtPadTo(line, 41) . it.name
        if it.dims != ''
            let line .= ' ' . it.dims
        endif
        if it.delim != ''
            " 逗号/分号紧跟信号名（允许 0 空格），但始终对齐到第 79 列
            let line = s:VdfmtPadTo(line, 79, 0) . it.delim
        endif
        if it.comment != ''
            let line = s:VdfmtPadTo(line, 81) . it.comment
        endif
        let newlines[it.idx] = line
    endfor

    call setline(start, newlines)
endfunction

" 新标签中打开文件
nnoremap gf <C-w>gf
nnoremap gF <C-w>gF

" 快速切换上/下标签页（原生的 gt/gT 功能）
" CTRL+左/右方向键
nnoremap <C-Left> gT
nnoremap <C-Right> gt

"----------------------------------------------------------------------
" Tabspace 按空格对齐多行代码
"----------------------------------------------------------------------
command! -range -nargs=0 Tabspace execute "'<,'>Tabularize / [^ ]/l0"

"----------------------------------------------------------------------
" NumberedColumn 可视选区插入递增数字
"----------------------------------------------------------------------
command! -nargs=? -range=% NC call NumberedColumn(<f-args>)

function! NumberedColumn(start_number) range
	let start_number = a:start_number
	if empty(start_number)
		let start_number = 0
	endif

	let col_start = virtcol("'<")
	let col_end = virtcol("'>")

	let line_num = 0
	for i in range(line("'<"), line("'>"))
		let new_number = line_num + start_number
		let insert_text = printf("%*s", col_end - col_start + 1, new_number)
		call setline(i, getline(i)[0:col_start - 1] . insert_text . getline(i)[col_end:])
		let line_num += 1
	endfor
endfunction

"----------------------------------------------------------------------
" 命名风格转换快捷键 Ctrl+m
"----------------------------------------------------------------------
vnoremap <C-m> yea<C-R>=SChangeCaseComplete()<CR>

func! SChangeCaseComplete()
  let word = @0
  let arr  = []
  let i    = 0
  let az_  = ''
  let aZ   = ''
  let flag = 0

  if stridx(word, '_') > 0
    let word = tolower(word)
  endif

  while i < strlen(word)
  " 判断是否为小写字母 or 0~9
    if (char2nr(word[i]) >= 97 && char2nr(word[i]) <= 122) || (char2nr(word[i]) >= 48 && char2nr(word[i]) <= 57)
      let az_ = az_.word[i]
      let aZ  = flag ? aZ.toupper(word[i]) : aZ.word[i]
      let flag = 0
    else
      if word[i] != '_'
        let az_ = az_.'_'.tolower(word[i])
        let aZ = aZ.toupper(word[i])
      else
        let az_ = az_.tolower(word[i])
        let flag = 1
      endif
    endif
    let i += 1
  endwhile

  call add(arr, {'word': word})
  call add(arr, {'word': toupper(word)})
  call add(arr, {'word': tolower(word)})
  call add(arr, {'word': az_})
  call add(arr, {'word': toupper(az_)})
  call add(arr, {'word': aZ})
  call add(arr, {'word': substitute(word, '_', ' ', 'g')})
  call complete(col('.') - strlen(word), arr)
  return ''
endfunc
