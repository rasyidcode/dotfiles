" 2026 vimrc config

call plug#begin()

Plug 'morhetz/gruvbox'
Plug 'vim-airline/vim-airline'
Plug 'prabirshrestha/vim-lsp'
Plug 'mattn/vim-lsp-settings'
Plug 'prabirshrestha/asyncomplete.vim'
Plug 'prabirshrestha/asyncomplete-lsp.vim'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

call plug#end()

" --- General Settings ---
"syntax on			        " Enable syntax highlighting
set number			        " Show line numbers
set relativenumber		    " Relative numbers help with jumping lines
set cursorline			    " Highlight the current line
" set clipboard=unnamedplus  " Use system clipboard
set noshowmode              " hide message from the bottom line
set mouse=a                 " enable mouse

set encoding=utf-8

" --- Backup and swap settings ---
set nobackup                  " No backup files
set nowritebackup             " No Temporary backup while writing
set noswapfile                " No Enable swap file, useful if crash recovery

set updatetime=300          " Reduce updatetime to 300ms to increase user experienced

" Reload externally changed files when there are no unsaved edits
set autoread
augroup auto_reload
    autocmd!
    autocmd FocusGained,BufEnter,CursorHold,CursorHoldI * checktime
augroup END

set signcolumn=yes          " Always show the signcolumn, otherwise it would shift the text each time diagnostic appear/become resolved

" Searching
set ignorecase              " Makes searches case-insentive by default
set smartcase               " Automatically switches to case-sensitive
set incsearch               " Enables incremental search
set hlsearch                " Highlights all matches found in the active buffer

" --- General Indentation ---
set tabstop=4               " Display tabs as four spaces
set softtabstop=-1          " Follow shiftwidth when editing
set shiftwidth=4            " Default indentation width
set expandtab               " Convert tabs to spaces
set autoindent              " Preserve indentation on new lines

" --- Filetype-Specific Indentation ---
filetype plugin indent on

augroup indentation
    autocmd!
    autocmd FileType javascript,javascriptreact,typescript,typescriptreact,json,yaml setlocal shiftwidth=2
    autocmd FileType c,cpp setlocal cindent
augroup END

" --- Keybindings ---
let mapleader = " "
nnoremap <leader>u :checktime<CR>

" --- Netrw settings
let g:netrw_keepdir = 1         " Preserved the project root
let g:netrw_banner = 1
let g:netrw_liststyle = 3
let g:netrw_browse_split = 0    " Re-use the same window when opening a file

" Hide temporary files and generated directories
" Press 'a' to cycle visibility modes
let g:netrw_list_hide = '\.sw[a-p]$,\.bak$,\~$,^\.git/$,^node_modules/$'
let g:netrw_hide = 1

nnoremap <leader>e :Explore<CR>

autocmd FileType netrw setlocal bufhidden=wipe  " Wipe Netrw directory buffers when leaving them

" --- Theming ---
set termguicolors
set background=dark

try
    colorscheme gruvbox
catch /^Vim\%((\a\+)\)\=:E185/
    colorscheme slate
endtry

" --- vim-airline/vim-airline ---
let g:airline_powerline_fonts = 1
let g:airline#extensions#tabline#enabled = 1
let g:airline#extensions#tabline#left_sep = ' '
let g:airline#extensions#tabline#left_alt_sep = '|'

" Force refresh
" imap <c-space> <Plug>(asyncomplete_force_refresh)

let g:lsp_diagnostic_enabled = 1 " Enable diagnostic

" --- prabirshrestha/asyncomplete.vim ---
let g:asyncomplete_auto_popup = 0

imap <C-Space>  <Plug>(asyncomplete_force_refresh)
imap <C-@>      <Plug>(asyncomplete_force_refresh)

inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <CR>    pumvisible() ? asyncomplete#close_popup() : "\<cr>"

" lsp mapping
function! s:on_lsp_buffer_enabled() abort
    setlocal omnifunc=lsp#complete
    setlocal signcolumn=yes
    if exists('+tagfunc') | setlocal tagfunc=lsp#tagfunc | endif
    nmap <buffer> gd <plug>(lsp-definition)
    nmap <buffer> gs <plug>(lsp-document-symbol-search)
    nmap <buffer> gS <plug>(lsp-workspace-symbol-search)
    nmap <buffer> gr <plug>(lsp-references)
    nmap <buffer> gi <plug>(lsp-implementation)
    nmap <buffer> gy <plug>(lsp-type-definition)
    nmap <buffer> <leader>rn <plug>(lsp-rename)
    nmap <buffer> [g <plug>(lsp-previous-diagnostic)
    nmap <buffer> ]g <plug>(lsp-next-diagnostic)
    nmap <buffer> K <plug>(lsp-hover)
    nmap <buffer> <leader>= <plug>(lsp-document-format)
    nnoremap <buffer> <expr> <leader>j lsp#scroll(+4)
    nnoremap <buffer> <expr> <leader>k lsp#scroll(-4)

    let g:lsp_format_sync_timeout = 1000
    autocmd! BufWritePre *.rs,*.go call execute('LspDocumentFormatSync')
    
    " refer to doc to add more commands
endfunction

augroup lsp_install
    au!
    " call s:on_lsp_buffer_enabled only for languages that has the server registered.
    autocmd User lsp_buffer_enabled call s:on_lsp_buffer_enabled()
augroup END

" folding
"set foldmethod=expr
"    \ foldexpr=lsp#ui#vim#folding#foldexpr()
"    \ foldtext=lsp#ui#vim#folding#foldtext()
"

" fuzzy finder settings
nnoremap <leader>f :Files<CR>
nnoremap <leader>g :GFiles<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>h :History<CR>
nnoremap <leader>l :Lines<CR>
nnoremap <leader>/ :BLines<CR>
nnoremap <leader>s :Rg<CR>

" buffer navigate
nnoremap H :bprevious<CR>
nnoremap L :bnext<CR>

" show capslock status
function! CapsLockStatus() abort
    let l:files = glob('/sys/class/leds/*::capslock/brightness', 0, 1)

    for l:file in l:files
        if filereadable(l:file) && get(readfile(l:file), 0, '0') ==# '1'
            return ' CAPS ON '
        endif
    endfor

    return ' CAPS OFF '
endfunction

let g:capslock_status = CapsLockStatus()
let g:airline_section_x = '%{g:capslock_status}'

function! RefreshCapsLockStatus(timer) abort
    let l:status = CapsLockStatus()
    if l:status !=# g:capslock_status
        let g:capslock_status = l:status
        redrawstatus
    endif
endfunction

if exists('*timer_start')
    if exists('g:capslock_timer')
        call timer_stop(g:capslock_timer)
    endif
    let g:capslock_timer = timer_start(500, function('RefreshCapsLockStatus'), {'repeat': -1})
endif
