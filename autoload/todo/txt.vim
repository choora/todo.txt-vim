" File:        todo.txt.vim
" Description: Todo.txt filetype detection
" Author:      Leandro Freitas <freitass@gmail.com>
" License:     Vim license
" Website:     http://github.com/freitass/todo.txt-vim
" Version:     0.4

" Export Context Dictionary for unit testing {{{1
function! s:get_SID()
    return matchstr(expand('<sfile>'), '<SNR>\d\+_')
endfunction
let s:SID = s:get_SID()
delfunction s:get_SID

function! todo#txt#__context__()
    return { 'sid': s:SID, 'scope': s: }
endfunction

" Functions {{{1
function! s:remove_priority()
    :s/^([a-zA-Z])\s\+//ge
endfunction

function! s:remove_date()
    s/^\(([a-zA-Z]) \)\?\d\{2,4\}-\d\{2\}-\d\{2\} /\1/e
endfunction

function! s:get_current_date()
    return strftime('%Y-%m-%d')
endfunction

function! todo#txt#prepend_date()
    execute 'normal! 0i' . s:get_current_date() . ' '
endfunction

function! todo#txt#replace_date()
    let current_line = getline('.')
    if (current_line =~ '^\(([a-zA-Z]) \)\?\d\{2,4\}-\d\{2\}-\d\{2\} ') &&
                \ exists('g:todo_existing_date') && g:todo_existing_date == 'n'
        return
    endif
    call s:remove_date()
    execute 's/^\(([a-zA-Z]) \)\?/\1' . s:get_current_date() . ' /'
endfunction

function! todo#txt#remove_date()
    call s:remove_date()
endfunction

function! todo#txt#mark_as_done()
    call s:remove_priority()
    call todo#txt#prepend_date()
    execute 'normal! 0ix '
endfunction

function! todo#txt#mark_all_as_done()
    :g!/^x /:call todo#txt#mark_as_done()
endfunction

function! todo#txt#remove_completed()
    let l:todo_file = expand('%:p')

    if !empty(get(g:, 'todo_done_path', ''))
        let l:done_file = g:todo_done_path
    else
        if !empty(get(g:, 'todo_done_filename', ''))
            let l:todo_done_filename = g:todo_done_filename
        elseif expand('%:t') ==# 'Todo.txt'
            let l:todo_done_filename = 'Done.txt'
        else
            let l:todo_done_filename = 'done.txt'
        endif
        let l:done_file = substitute(substitute(l:todo_file, 'todo.txt$', l:todo_done_filename, ''), 'Todo.txt$', l:todo_done_filename, '')
    endif
    if resolve(fnamemodify(l:done_file, ':p')) ==# resolve(l:todo_file)
        echoerr 'Archive path matches the current file'
        return
    endif

    let l:completed = []
    let l:line_numbers = []
    for l:lnum in range(1, line('$'))
        let l:text = getline(l:lnum)
        if l:text =~# '^x '
            call add(l:completed, l:text)
            call add(l:line_numbers, l:lnum)
        endif
    endfor
    " If the archive lacks a trailing newline, prepend one to the pending entries
    " so the first entry starts on a new line
    if !empty(l:completed) && getfsize(l:done_file) > 0 && readfile(l:done_file, 'b', -1) !=# ['']
        call insert(l:completed, '')
    endif
    if !empty(l:completed) && writefile(l:completed, l:done_file, 'a') == 0
        for l:lnum in reverse(l:line_numbers)
            execute l:lnum . 'delete _'
        endfor
    endif
endfunction

function! todo#txt#sort_by_context() range
    execute a:firstline . "," . a:lastline . "sort /\\(^\\| \\)\\zs@[^[:blank:]]\\+/ r"
endfunction

function! todo#txt#sort_by_project() range
    execute a:firstline . "," . a:lastline . "sort /\\(^\\| \\)\\zs+[^[:blank:]]\\+/ r"
endfunction

function! todo#txt#sort_by_date() range
    let l:date_regex = "\\d\\{2,4\\}-\\d\\{2\\}-\\d\\{2\\}"
    execute a:firstline . "," . a:lastline . "sort /" . l:date_regex . "/ r"
    execute a:firstline . "," . a:lastline . "g!/" . l:date_regex . "/m" . a:lastline
endfunction

function! todo#txt#sort_by_due_date() range
    let l:date_regex = "due:\\d\\{2,4\\}-\\d\\{2\\}-\\d\\{2\\}"
    execute a:firstline . "," . a:lastline . "sort /" . l:date_regex . "/ r"
    execute a:firstline . "," . a:lastline . "g!/" . l:date_regex . "/m" . a:lastline
endfunction

" Increment and Decrement The Priority
:set nf=octal,hex,alpha

function! todo#txt#prioritize_increase()
    normal! 0f)h
endfunction

function! todo#txt#prioritize_decrease()
    normal! 0f)h
endfunction

function! todo#txt#prioritize_add(priority)
    " Need to figure out how to only do this if the first visible letter in a line is not (
    :call todo#txt#prioritize_add_action(a:priority)
endfunction

function! todo#txt#prioritize_add_action(priority)
    execute 's/^\(([a-zA-Z]) \)\?/(' . a:priority . ') /'
endfunction

function! todo#txt#prioritize_remove()
    :call s:remove_priority()
endfunction

" Modeline {{{1
" vim: ts=8 sw=4 sts=4 et foldenable foldmethod=marker foldcolumn=1
