call plug#begin()
  Plug 'fatih/vim-go', { 'commit': '47694979496d4bf2e90ce75d95f1dec3f41cbefb', 'do': ':GoUpdateBinaries' }
  Plug 'neoclide/coc.nvim', { 'commit': '5f73f170e3954705abf4b943cca3ef79965af76d', 'branch': 'release' }
  Plug 'preservim/nerdtree', { 'commit': '690d061b591525890f1471c6675bcb5bdc8cdff9' }
  Plug 'Xuyuanp/nerdtree-git-plugin', { 'commit': 'e1fe727127a813095854a5b063c15e955a77eafb' }
  Plug 'vim-airline/vim-airline', { 'commit': '059052c8ed4252e90398271c831a9aafd35a84c9' }
  Plug 'vim-airline/vim-airline-themes', { 'commit': '77aab8c6cf7179ddb8a05741da7e358a86b2c3ab' }
  Plug 'tpope/vim-fugitive', { 'commit': '3b753cf8c6a4dcde6edee8827d464ba9b8c4a6f0' }
  Plug 'christoomey/vim-tmux-navigator', { 'commit': 'fb217852efb294a50a10507fc8d53709696b6e23' }
  Plug 'flazz/vim-colorschemes', { 'commit': 'fd8f122cef604330c96a6a6e434682dbdfb878c9' }
  Plug 'dracula/vim', { 'commit': 'c689958744a93851b870e17ede7e9cbd28bc7cf8', 'as': 'dracula' }
call plug#end()

"------------------------------------------------------------------------------
" General Settings
"------------------------------------------------------------------------------

" Change how vim represents characters on the scre:en
set encoding=utf-8

" Set the encoding of files written
set fileencoding=utf-8

set undodir=~/.vim/undodir
let s:undo_dir = expand(&undodir)
call mkdir(s:undo_dir, 'p', 0700)
if getftype(s:undo_dir) ==# 'dir' && (getfperm(s:undo_dir) ==# 'rwx------' || setfperm(s:undo_dir, 'rwx------'))
  set undofile
else
  set noundofile
endif

let s:private_files = [
      \ '.env', '.env.*', '*.pem', '*.key', '*.p12', '*.pfx',
      \ 'id_rsa', 'id_ed25519', '*.kubeconfig', 'kubeconfig',
      \ '.netrc', '.npmrc', '.pypirc', '.git-credentials', '.gitcookies',
      \ '*/.ssh/*', '*/.gnupg/*', '*/.aws/*', '*/.kube/*',
      \ '*/.gcloud_credentials/*', '*/.config/gcloud/*', '*/.docker/config.json',
      \ ]
augroup private_files
  autocmd!
  execute 'autocmd BufReadPre,BufNewFile,BufFilePost,BufWritePre' join(s:private_files, ',')
        \ 'setlocal noundofile noswapfile'
augroup END
execute 'set backupskip+=' . join(s:private_files, ',')

" Allow backspace to delete indentation and inserted text
" i.e. how it works in most programs
set backspace=indent,eol,start
" indent  allow backspacing over autoindent
" eol     allow backspacing over line breaks (join lines)
" start   allow backspacing over the start of insert; CTRL-W and CTRL-U
"        stop once at the start of insert.

"------------------------------------------------------------------------------
" VIM user interface
"------------------------------------------------------------------------------

" Make sure that coursor is always vertically centered on j/k moves
set so=999

" add vertical lines on columns
set colorcolumn=80,120

" Show line, column number, and relative position within a file in the status line
set ruler

" Show line numbers - could be toggled on/off on-fly by pressing F6
set relativenumber

"------------------------------------------------------------------------------
" Colors and Fonts
"------------------------------------------------------------------------------

" Enable syntax highlighting
syntax enable

" Set 256 colors
set t_Co=256

try
  colorscheme dracula
catch
endtry

"------------------------------------------------------------------------------
" Text, tab and indent related
"------------------------------------------------------------------------------

" Use spaces instead of tabs
set expandtab

" Be smart when using tabs ;)
set smarttab

" 1 tab == 4 spaces
set shiftwidth=4
set tabstop=4

autocmd Filetype yaml setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2

" -------------------------------------------------------------------------------------------------
" coc.nvim default settings
" -------------------------------------------------------------------------------------------------

" if hidden is not set, TextEdit might fail.
set hidden

" Better display for messages
set cmdheight=1

" Smaller updatetime for CursorHold & CursorHoldI
set updatetime=300

" don't give |ins-completion-menu| messages.
set shortmess+=c

" always show signcolumns
set signcolumn=yes

" Use tab for trigger completion with characters ahead and navigate.
" Use command ':verbose imap <tab>' to make sure tab is not mapped by other plugin.
inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ <SID>check_back_space() ? "\<TAB>" :
      \ coc#refresh()
inoremap <expr><S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"

function! s:check_back_space() abort
  let col = col('.') - 1
  return !col || getline('.')[col - 1]  =~# '\s'
endfunction

" Use <c-space> to trigger completion.
inoremap <silent><expr> <c-space> coc#refresh()

" Use `[c` and `]c` to navigate diagnostics
nmap <silent> [c <Plug>(coc-diagnostic-prev)
nmap <silent> ]c <Plug>(coc-diagnostic-next)

" Remap keys for gotos
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)

" Use U to show documentation for the word under the cursor.
nnoremap <silent> U :call <SID>show_documentation()<CR>

function! s:show_documentation() abort
  if get(g:, 'coc_service_initialized', 0) && CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    normal! K
  endif
endfunction

" Remap for rename current word
nmap <leader>rn <Plug>(coc-rename)

" Remap for format selected region
vmap <leader>f  <Plug>(coc-format-selected)
nmap <leader>f  <Plug>(coc-format-selected)

" Show all diagnostics
nnoremap <silent> <space>a  :<C-u>CocList diagnostics<cr>

" Manage extensions
nnoremap <silent> <space>e  :<C-u>CocList extensions<cr>

" Show commands
nnoremap <silent> <space>c  :<C-u>CocList commands<cr>

" Find symbol of current document
nnoremap <silent> <space>o  :<C-u>CocList outline<cr>

" Search workspace symbols
nnoremap <silent> <space>s  :<C-u>CocList -I symbols<cr>

" Do default action for next item.
nnoremap <silent> <space>j  :<C-u>CocNext<CR>

" Do default action for previous item.
nnoremap <silent> <space>k  :<C-u>CocPrev<CR>

" Resume latest coc list
nnoremap <silent> <space>p  :<C-u>CocListResume<CR>

" disable vim-go :GoDef short cut (gd)
" coc.nvim owns gd, talking to gopls as configured in coc-settings.json
let g:go_def_mapping_enabled = 0

" coc.nvim runs the only gopls; vim-go's own would be a second full copy
let g:go_gopls_enabled = 0

" Also run `goimports` on your current file on every save
" Might be be slow on large codebases, if so, just comment it out
let g:go_fmt_command = "goimports"

"------------------------------------------------------------------------------
" NERDTree Settings
"------------------------------------------------------------------------------

map <C-n> :NERDTreeToggle<CR>

" If more than one window and previous buffer was NERDTree, go back to it.
autocmd BufEnter * if bufname('#') =~# "^NERD_tree_" && winnr('$') > 1 | b# | endif

" Open NERDTree if vim is opened on a folder
autocmd StdinReadPre * let s:std_in=1
autocmd VimEnter * if argc() == 0 && !exists("s:std_in") | NERDTree | endif

" Show hidden files by default in NERDTree
let NERDTreeShowHidden=1

" Close VIM if only window left is NERDTree
autocmd bufenter * if (winnr("$") == 1 && exists("b:NERDTree") && b:NERDTree.isTabTree()) | q | endif

"------------------------------------------------------------------------------
" Airline Settings
"------------------------------------------------------------------------------

" air-line plugin specific commands
let g:airline_powerline_fonts = 1

if !exists('g:airline_symbols')
    let g:airline_symbols = {}
endif

" airline symbols
let g:airline_left_sep = ''
let g:airline_left_alt_sep = ''
let g:airline_right_sep = ''
let g:airline_right_alt_sep = ''
let g:airline_symbols.branch = ''
let g:airline_symbols.readonly = ''
let g:airline_symbols.linenr = ''
let g:airline_symbols.paste = '∥'
let g:airline_symbols.whitespace = 'Ξ'

" Set Airline theme
let g:airline_theme = 'dracula'
