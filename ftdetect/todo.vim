" File:        todo.txt.vim
" Description: Todo.txt filetype detection
" Author:      Leandro Freitas <freitass@gmail.com>
" License:     Vim license
" Website:     http://github.com/freitass/todo.txt-vim
" Version:     0.1

autocmd BufNewFile,BufRead [Tt]odo.txt set filetype=todo
autocmd BufNewFile,BufRead *.[Tt]odo.txt set filetype=todo
autocmd BufNewFile,BufRead [Dd]one.txt set filetype=todo
autocmd BufNewFile,BufRead *.[Dd]one.txt set filetype=todo

function! s:detect_custom_pattern()
    for l:pattern in get(g:, 'todo_file_patterns', [])
        if expand('<afile>:t') =~# glob2regpat(l:pattern)
            setlocal filetype=todo
            return
        endif
    endfor
endfunction

autocmd BufNewFile,BufRead * call s:detect_custom_pattern()
