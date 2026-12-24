-- General Settings
vim.opt.number = true             -- Show line numbers
vim.opt.relativenumber = true     -- Show relative line numbers
vim.opt.mouse = 'a'               -- Enable mouse support
vim.opt.clipboard = 'unnamedplus' -- Sync with system clipboard (optional)
vim.opt.cursorline = true         -- Highlight current line
vim.opt.termguicolors = true      -- Better color support

-- Tabs & Indentation
vim.opt.expandtab = true          -- Convert tabs to spaces
vim.opt.tabstop = 2               -- 1 tab = 2 spaces
vim.opt.shiftwidth = 2            -- Indentation depth
vim.opt.softtabstop = 2
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.wrap = true               -- Wrap long lines

-- Search
vim.opt.ignorecase = true         -- Case insensitive searching
vim.opt.smartcase = true          -- Case sensitive if pattern has uppercase
vim.opt.incsearch = true          -- Incremental search
vim.opt.hlsearch = true           -- Highlight search results

-- UI & Performance
vim.opt.showcmd = true
vim.opt.wildmenu = true
vim.opt.undofile = true
vim.opt.showmatch = true
vim.opt.completeopt = { 'menu', 'menuone', 'noselect' }

-- Appearance
vim.cmd("colorscheme habamax")
local function transparent_bg()
  for _, grp in ipairs({ 'Normal', 'NormalNC', 'NormalFloat', 'FloatBorder', 'SignColumn', 'EndOfBuffer' }) do
    vim.api.nvim_set_hl(0, grp, { bg = 'none' })
  end
end
transparent_bg()
vim.api.nvim_create_autocmd('ColorScheme', { callback = transparent_bg })

-- Mappings (Control + Arrows for Tabs)
vim.keymap.set('n', '<C-Right>', ':tabnext<CR>', { silent = true })
vim.keymap.set('n', '<C-Left>', ':tabprevious<CR>', { silent = true })
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>', { silent = true })

vim.pack.add({
    -- 'https://github.com/github/copilot.vim',
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/nvim-mini/mini.nvim',
    'https://github.com/MeanderingProgrammer/render-markdown.nvim'
})

require('render-markdown').setup({})

