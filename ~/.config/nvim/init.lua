-- ~/.config/nvim/init.lua
-- 'telescope' depends on system pkg 'ripgrep'
-- below optiosn can be disabled by prefixing the command with !
vim.cmd("set expandtab")
vim.cmd("set tabstop=2")
vim.cmd("set softtabstop=2")
vim.cmd("set shiftwidth=2")
vim.cmd("set number")
vim.cmd("set cursorline")
vim.g.mapleader = " "

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

local plugins = {
    {
        "catppuccin/nvim",
        name = "catppuccin",
        priority = 1000,
        config = function()
            require("catppuccin").setup()
            vim.cmd.colorscheme "catppuccin"
        end
    },
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.8",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local builtin = require("telescope.builtin")
            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
            vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Telescope live grep" })
            vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
            vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })
        end
    },
    {
        "nvim-telescope/telescope-file-browser.nvim",
        dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" },
        config = function()
            vim.keymap.set("n", "<space>fb", ":Telescope file_browser<CR>")
        end
    },
    --{
    --    "nvim-treesitter/nvim-treesitter",
    --    build = ":TSUpdate",
        --config = function()
        --    local configs = require("nvim-treesitter.configs")
        --    configs.setup({
        --        ensure_installed = { "bash", "c", "cpp", "go", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline", "javascript", "html", "python", "yaml" },
        --        sync_install = false,
        --        highlight = { enable = true },
        --        indent = { enable = true },
        --    })
        --end
    --}
}
local opts = {}

require("lazy").setup(plugins, opts)
require("telescope").load_extension "file_browser"
