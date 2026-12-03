-- ╔══════════════════════════════════════════════════════════════════════════╗
-- ║                     Extra Features - Fun & Power Pack                    ║
-- ║          Duck, Matrix, Colors, Zen Mode, and more!                       ║
-- ╚══════════════════════════════════════════════════════════════════════════╝

return {
    -- 🦆 Duck Debugger - Rubber Duck Programming
    {
        "tamton-aquib/duck.nvim",
        keys = {
            { "<leader>Fdd", function() require("duck").hatch() end, desc = "Duck: Hatch 🦆" },
            { "<leader>Fdk", function() require("duck").cook() end, desc = "Duck: Cook 🍗" },
            { "<leader>Fda", function() require("duck").hatch("🦀") end, desc = "Duck: Hatch Crab 🦀" },
        },
    },

    -- 🟢 Matrix Rain - Cellular Automaton
    {
        "eandrju/cellular-automaton.nvim",
        cmd = "CellularAutomaton",
        keys = {
            { "<leader>Fml", "<cmd>CellularAutomaton make_it_rain<CR>", desc = "Matrix Rain 🟢" },
            { "<leader>Fms", "<cmd>CellularAutomaton scramble<CR>", desc = "Matrix Scramble" },
            { "<leader>Fmg", "<cmd>CellularAutomaton game_of_life<CR>", desc = "Game of Life" },
        },
    },

    -- 🎨 Color Highlighter - Show colors inline
    {
        "catgoose/nvim-colorizer.lua",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("colorizer").setup({
                filetypes = {
                    "*",
                    css = { parsers = { css = true } },   -- all CSS formats, incl. names
                    scss = { parsers = { css = true } },
                },
                options = {
                    parsers = {
                        names = { enable = false },        -- no "Blue", "red" outside CSS
                        hex = { rrggbbaa = true },          -- #RGB, #RRGGBB, #RRGGBBAA
                        rgb = { enable = true },            -- rgb() / rgba()
                        hsl = { enable = true },            -- hsl() / hsla()
                    },
                    display = { mode = "background" },
                },
            })

            vim.keymap.set("n", "<leader>uc", "<cmd>ColorizerToggle<CR>", { desc = "Toggle Color Highlight" })
        end,
    },

    -- 🌊 Smooth Scrolling
    {
        "karb94/neoscroll.nvim",
        event = "VeryLazy",
        config = function()
            require("neoscroll").setup({
                mappings = { "<C-u>", "<C-d>", "<C-b>", "<C-f>", "zt", "zz", "zb" },
                hide_cursor = true,
                stop_eof = true,
                respect_scrolloff = false,
                cursor_scrolls_alone = true,
                easing_function = "quadratic",  -- Default easing function
                pre_hook = nil,
                post_hook = nil,
            })
        end,
    },

    -- 🧘 Zen Mode - Distraction-free coding
    {
        "folke/zen-mode.nvim",
        cmd = "ZenMode",
        keys = {
            { "<leader>uz", "<cmd>ZenMode<CR>", desc = "Zen Mode 🧘" },
        },
        dependencies = {
            "folke/twilight.nvim",  -- Dims inactive code
        },
        config = function()
            require("zen-mode").setup({
                window = {
                    width = 120,
                    options = {
                        number = false,
                        relativenumber = false,
                        signcolumn = "no",
                        cursorline = false,
                    },
                },
                plugins = {
                    twilight = { enabled = true },
                    gitsigns = { enabled = false },
                },
            })

            require("twilight").setup({
                dimming = {
                    alpha = 0.25,
                },
            })
        end,
    },

    -- 🌈 Indent Rainbow (update existing indent-blankline)
    -- This enhances the existing indent-blankline config in ui.lua

    -- 📬 Beautiful Notifications
    {
        "rcarriga/nvim-notify",
        config = function()
            local notify = require("notify")
            notify.setup({
                stages = "fade_in_slide_out",
                timeout = 3000,
                background_colour = "#000000",
                icons = {
                    ERROR = "",
                    WARN = "",
                    INFO = "",
                    DEBUG = "",
                    TRACE = "✎",
                },
            })

            -- Set as default notification handler
            vim.notify = notify

            -- Keybindings
            vim.keymap.set("n", "<leader>un", function()
                require("notify").dismiss({ silent = true, pending = true })
            end, { desc = "Dismiss Notifications" })

            vim.keymap.set("n", "<leader>uh", "<cmd>Telescope notify<CR>", { desc = "Notification History" })
        end,
    },

    -- 📝 Markdown Enhanced (better rendering in NeoVim)
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown" },
        keys = {
            { "<leader>um", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle Markdown Render" },
        },
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            require("render-markdown").setup({
                enabled = true,
                heading = {
                    enabled = true,
                    sign = true,
                    icons = { "\u{f0ca1} ", "\u{f0ca3} ", "\u{f0ca5} ", "\u{f0ca7} ", "\u{f0ca9} ", "\u{f0cab} " },
                },
                code = {
                    enabled = true,
                    sign = true,
                    style = "full",
                },
                bullet = {
                    enabled = true,
                    icons = { "●", "○", "◆", "◇" },
                },
            })
        end,
    },

    -- 🌐 HTTP client for .http / .rest files: pure Lua on top of curl, no
    -- scripts in request files, no own parser. Pinned to a reviewed commit.
    {
        "EfrainTlapale/req.nvim",
        commit = "0c085ded764660e939cd4bf736e94f7a3f3342b9",
        ft = "http",
        init = function()
            vim.filetype.add({ extension = { rest = "http" } })
        end,
        opts = {},
        keys = {
            { "<leader>rr", function() require("req").run() end, ft = "http", desc = "Run request" },
            { "<leader>rc", function() require("req").copy() end, ft = "http", desc = "Copy as curl" },
            { "<leader>re", function() require("req").set_env() end, ft = "http", desc = "Select environment" },
            { "<leader>rx", function() require("req").cancel() end, ft = "http", desc = "Cancel request" },
            { "]r", function() require("req").jump_next() end, ft = "http", desc = "Next request" },
            { "[r", function() require("req").jump_prev() end, ft = "http", desc = "Previous request" },
        },
    },

    -- 🔭 Telescope extension for notifications
    {
        "nvim-telescope/telescope.nvim",
        optional = true,
        dependencies = {
            "rcarriga/nvim-notify",
        },
        config = function()
            require("telescope").load_extension("notify")
        end,
    },
}
