"======================================================================
"
" init-tabsize.vim - 大部分人对 tabsize 都有自己的设置，改这里即可
"
" Created by skywind on 2018/05/30
" Last Modified: 2018/05/30 22:05:44
"
"======================================================================
" vim: set ts=4 sw=4 tw=78 noet :


"----------------------------------------------------------------------
" 默认缩进模式（可以后期覆盖）
"----------------------------------------------------------------------

" =============================================================
"                           tab键设置
" =============================================================
set expandtab                               "tab自动转换空格
set softtabstop=4                           "使得按退格键时可以一次删掉 4 个空格
set tabstop=4                               "设定tab长度为4
set shiftwidth=4                            "设定 << 和 >> 命令移动时的宽度为 4
"set autoindent                             "设定自动缩进

" " 设置缩进宽度
" set sw=4
" 
" " 设置 TAB 宽度
" set ts=4
" 
" " 禁止展开 tab (noexpandtab)
" set noet
" 
" " 如果后面设置了 expandtab 那么展开 tab 为多少字符
" set softtabstop=4


augroup PythonTab
	au!
	" 如果你需要 python 里用 tab，那么反注释下面这行字，否则vim会在打开py文件
	" 时自动设置成空格缩进。
	au FileType python setlocal shiftwidth=4 softtabstop=4 tabstop=4 expandtab
augroup END

"----------------------------------------------------------------------
" Verilog / SystemVerilog 缩进宽度（可配置，默认 4 个空格）
"
" 想改成 3 个空格，在 ~/.vimrc 里 source init.vim 之后加一行：
"       let g:verilog_indent_width = 3
" 会话中临时切换用命令：
"       :VerilogIndent 3      " 改全局值，并对已打开的相关缓冲区生效
"       :VerilogIndent 4      " 切回 4 空格
" 只改当前缓冲区而保留全局值：
"       :setlocal sw=3 sts=3 ts=3
"----------------------------------------------------------------------
if !exists('g:verilog_indent_width')
	let g:verilog_indent_width = 4
endif

" 把 g:verilog_indent_width 应用到当前缓冲区（expandtab 始终开启）
function! s:VerilogIndentApply() abort
	let l:w = str2nr(get(g:, 'verilog_indent_width', 4))
	if l:w <= 0
		let l:w = 4
	endif
	let &l:shiftwidth = l:w
	let &l:softtabstop = l:w
	let &l:tabstop = l:w
	setlocal expandtab
endfunction

" :VerilogIndent [宽度] —— 不带参数则按当前全局值重设当前缓冲区
function! s:VerilogIndentCommand(width) abort
	if a:width != ''
		let l:w = str2nr(a:width)
		if l:w <= 0
			echoerr 'VerilogIndent: 宽度必须是正整数：' . a:width
			return
		endif
		let g:verilog_indent_width = l:w
		" 已经打开的 verilog / systemverilog 缓冲区一并生效
		for l:info in getbufinfo({'bufloaded': 1})
			if index(['verilog', 'systemverilog'], getbufvar(l:info.bufnr, '&filetype')) >= 0
				call setbufvar(l:info.bufnr, '&shiftwidth', l:w)
				call setbufvar(l:info.bufnr, '&softtabstop', l:w)
				call setbufvar(l:info.bufnr, '&tabstop', l:w)
				call setbufvar(l:info.bufnr, '&expandtab', 1)
			endif
		endfor
	endif
	call s:VerilogIndentApply()
	echo 'Verilog/SV 缩进宽度：' . g:verilog_indent_width . ' 空格'
endfunction

command! -nargs=? -bar VerilogIndent call s:VerilogIndentCommand(<q-args>)

augroup VerilogTab
	au!
	" 直接写 s: 调用：autocmd 会保留定义时的脚本上下文；
	" expand('<SID>') 在部分 Vim 版本（如 8.0）里为空，会变成
	" call VerilogIndentApply() 而报 E117
	au FileType verilog,systemverilog call s:VerilogIndentApply()
augroup END

augroup VimTab
    au!
    au FileType vim setlocal noexpandtab tabstop=4 shiftwidth=4 softtabstop=4
augroup END

