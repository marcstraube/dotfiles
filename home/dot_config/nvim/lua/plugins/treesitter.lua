-- ╔══════════════════════════════════════════════════════════════════════════╗
-- ║                       Treesitter - Syntax Highlighting                   ║
-- ║              AST-based parsing for better highlighting                   ║
-- ╚══════════════════════════════════════════════════════════════════════════╝
--
-- nvim-treesitter `main` branch (full rewrite, no `nvim-treesitter.configs`).
-- Requires the `tree-sitter` CLI (pacman: tree-sitter-cli) to build parsers.
-- Highlighting/indent are started per buffer via a FileType autocmd.
-- Incremental selection is built into Neovim 0.12 (v_an / v_in).

-- Own install dir: the default (stdpath("data")/site) is shared with plugins
-- that drop their own parsers/queries there, which :TSUpdate
-- would then treat as its own ("Parser not available for language ...").
local install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "treesitter")

local ensure_installed = {
    "php",
    "javascript",
    "typescript",
    "tsx",
    "python",
    "c",
    "sql",
    "css",
    "scss",
    "html",
    "json",
    "yaml",
    "markdown",
    "markdown_inline",
    "bash",
    "http",
    "lua",
    "vim",
    "vimdoc",
    "regex",
}

local function ts_setup()
    require("nvim-treesitter").setup({ install_dir = install_dir })
end

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- main branch does not support lazy-loading
        build = function()
            ts_setup()
            vim.cmd("TSUpdate")
        end,
        config = function()
            ts_setup()
            local ts = require("nvim-treesitter")

            -- Install missing parsers (no-op for already installed ones)
            ts.install(ensure_installed)

            local function attach(buf, lang)
                if not vim.api.nvim_buf_is_valid(buf) then
                    return
                end
                if not pcall(vim.treesitter.start, buf, lang) then
                    return
                end
                if vim.treesitter.query.get(lang, "indents") then
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang then
                        return
                    end
                    -- Only installed parsers (ensure_installed or :TSInstall);
                    -- opening a file never downloads and compiles one.
                    if vim.treesitter.language.add(lang) then
                        attach(args.buf, lang)
                    end
                end,
            })

            -- Incremental selection (built-in v_an / v_in since Neovim 0.12)
            vim.keymap.set("n", "<C-space>", "van", { remap = true, desc = "Start node selection" })
            vim.keymap.set("x", "<C-space>", "an", { remap = true, desc = "Expand node selection" })
            vim.keymap.set("x", "<bs>", "in", { remap = true, desc = "Shrink node selection" })
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        event = "VeryLazy",
        config = function()
            require("nvim-treesitter-textobjects").setup({
                select = { lookahead = true },
                move = { set_jumps = true },
            })

            local select = require("nvim-treesitter-textobjects.select")
            local move = require("nvim-treesitter-textobjects.move")
            local swap = require("nvim-treesitter-textobjects.swap")
            local map = vim.keymap.set

            -- Select
            for keys, capture in pairs({
                ["af"] = "@function.outer",
                ["if"] = "@function.inner",
                ["ac"] = "@class.outer",
                ["ic"] = "@class.inner",
                ["aa"] = "@parameter.outer",
                ["ia"] = "@parameter.inner",
            }) do
                map({ "x", "o" }, keys, function()
                    select.select_textobject(capture, "textobjects")
                end, { desc = "Select " .. capture })
            end

            -- Move
            for keys, spec in pairs({
                ["]f"] = { move.goto_next_start, "@function.outer" },
                ["]c"] = { move.goto_next_start, "@class.outer" },
                ["]F"] = { move.goto_next_end, "@function.outer" },
                ["]C"] = { move.goto_next_end, "@class.outer" },
                ["[f"] = { move.goto_previous_start, "@function.outer" },
                ["[c"] = { move.goto_previous_start, "@class.outer" },
                ["[F"] = { move.goto_previous_end, "@function.outer" },
                ["[C"] = { move.goto_previous_end, "@class.outer" },
            }) do
                map({ "n", "x", "o" }, keys, function()
                    -- In diff mode ]c / [c keep their Vim meaning: next/previous change
                    if vim.wo.diff and keys:find("[cC]") then
                        return vim.cmd("normal! " .. keys)
                    end
                    spec[1](spec[2], "textobjects")
                end, { desc = "Goto " .. spec[2] })
            end

            -- Swap
            map("n", "<leader>ls", function()
                swap.swap_next("@parameter.inner")
            end, { desc = "Swap with next parameter" })
            map("n", "<leader>lS", function()
                swap.swap_previous("@parameter.inner")
            end, { desc = "Swap with previous parameter" })
        end,
    },
}
