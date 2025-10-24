call plug#begin(stdpath('data') . '/plugged')
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'} 
Plug 'rebelot/kanagawa.nvim'
Plug 'nvim-tree/nvim-tree.lua'
Plug 'nvim-tree/nvim-web-devicons'
Plug 'ludovicchabant/vim-gutentags'
Plug 'neovim/nvim-lspconfig'
Plug 'vim-airline/vim-airline'
Plug 'danymat/neogen'
Plug 'vim-autoformat/vim-autoformat'
Plug 'hrsh7th/cmp-nvim-lsp'
Plug 'hrsh7th/cmp-buffer'
Plug 'hrsh7th/cmp-path'
Plug 'hrsh7th/cmp-cmdline' 
Plug 'hrsh7th/nvim-cmp'
Plug 'hrsh7th/cmp-vsnip'
Plug 'hrsh7th/vim-vsnip'
Plug 'nvim-lua/plenary.nvim'
Plug 'nvim-telescope/telescope.nvim', { 'tag': '0.1.8' }
Plug 'mfussenegger/nvim-jdtls'
call plug#end()

" Colorscheme
colorscheme kanagawa-dragon

" Autoformat on save
autocmd BufWritePre *.c,*.h,*.java,*.py Autoformat

" Tags
set statusline+=%{gutentags#statusline()}

" Exec command
command Exec set splitright | vnew | set filetype=sh | read !sh #
vmap <space> "xy:@x<CR>

" Python host
let g:python3_host_prog="/usr/bin/python3"

" Load Lua configs
lua require('settings')
lua require('keymaps')
lua require('plugins.treesitter')
lua require('plugins.nvim-tree')
lua require('plugins.web-devicons')
lua require('plugins.cmp')
lua require('plugins.lsp')
lua require('plugins.neogen')
