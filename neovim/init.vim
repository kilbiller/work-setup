set nocompatible            " disable compatibility to old-time vi
set showmatch               " show matching brackets.
set ignorecase              " case insensitive matching
set mouse=v                 " middle-click paste with mouse
set hlsearch                " highlight search results
set autoindent              " indent a new line the same amount as the line just typed
set number                  " add line numbers
set wildmode=longest,list   " get bash-like tab completions
filetype plugin indent on   " allows auto-indenting depending on file type
set tabstop=4               " number of columns occupied by a tab character

call plug#begin('~/.config/nvim/plugged')

Plug 'nvim-treesitter/nvim-treesitter', {'branch': 'main', 'do': ':TSUpdate'}
Plug 'arcticicestudio/nord-vim'

call plug#end()

colorscheme nord

lua << EOF
-- Parsers to use. install.sh installs them (needs the tree-sitter CLI and a C compiler);
-- by hand: :TSInstall <name>
vim.g.ts_parsers = { "typescript", "php", "json", "html", "fish", "dockerfile", "css" }

-- Neovim does the highlighting: start it for those filetypes (no error if a parser is missing)
vim.api.nvim_create_autocmd('FileType', {
  pattern = vim.g.ts_parsers,
  callback = function() pcall(vim.treesitter.start) end,
})
EOF
