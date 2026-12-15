call plug#begin(stdpath('data') . '/plugged')
Plug 'nvim-treesitter/nvim-treesitter', {'do': ':TSUpdate'} 

" Nvim Tree
Plug 'nvim-tree/nvim-tree.lua'

" Lsp config
Plug 'neovim/nvim-lspconfig'

" Airline

" Lsp stuff
Plug 'hrsh7th/cmp-nvim-lsp'
Plug 'hrsh7th/cmp-buffer'
Plug 'hrsh7th/cmp-path'
Plug 'hrsh7th/cmp-cmdline' 
Plug 'hrsh7th/nvim-cmp'
Plug 'hrsh7th/cmp-vsnip'
Plug 'hrsh7th/vim-vsnip'

Plug 'nvim-lua/plenary.nvim'

" Telescope
Plug 'nvim-telescope/telescope.nvim', { 'branch' : 'master' }

" Java
Plug 'mfussenegger/nvim-jdtls'
Plug 'mfussenegger/nvim-dap'
Plug 'rcarriga/nvim-dap-ui'
Plug 'nvim-neotest/nvim-nio' " Dap depends on this

" Latex 
Plug 'lervag/vimtex'
call plug#end()

" Latex 
" let g:vimtex_view_method="zathura"

" Colorscheme
colorscheme retrobox

" Exec command
command Exec set splitright | vnew | set filetype=sh | read !sh #
vmap <space> "xy:@x<CR>

" Python host
let g:python3_host_prog="/usr/bin/python3"

" Load Lua configs
lua require('settings')
lua require('plugins.nvim-tree')
lua require('plugins.telescope')
lua require('plugins.cmp')
lua require('plugins.lsp')
lua require('plugins.dap')
lua require('plugins.dap-c')
