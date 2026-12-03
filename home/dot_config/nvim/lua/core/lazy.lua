-- ╔══════════════════════════════════════════════════════════════════════════╗
-- ║                      lazy.nvim Plugin Manager Setup                      ║
-- ╚══════════════════════════════════════════════════════════════════════════╝

-- No lua/plugins/ (e.g. left out with .chezmoiignore on servers): run
-- without plugins and without fetching anything.
local uv = vim.uv or vim.loop -- vim.uv from nvim 0.10 on
local config = vim.fn.stdpath("config")
if not uv.fs_stat(config .. "/lua/plugins") then
    return
end

-- The plugin specs need nvim 0.12 (nvim-treesitter main, vim.lsp.config).
-- Older versions (e.g. EPEL on EL9) run with options and keymaps only.
if vim.fn.has("nvim-0.12") == 0 then
    local v = vim.version()
    vim.notify(("nvim %d.%d is older than 0.12: starting without plugins"):format(v.major, v.minor), vim.log.levels.WARN)
    return
end

-- lazy.nvim bootstrap. Without git, or when the clone fails, nvim starts
-- without plugins.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not uv.fs_stat(lazypath) then
    if vim.fn.executable("git") == 0 then
        return
    end
    vim.fn.system({
        "git", "clone", "--quiet", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.fn.delete(lazypath, "rf")
        vim.notify("lazy.nvim: clone failed, starting without plugins", vim.log.levels.WARN)
        return
    end
end
vim.opt.rtp:prepend(lazypath)

local ok_lazy, lazy = pcall(require, "lazy")
if not ok_lazy then
    return
end

-- lazy.nvim Setup
lazy.setup({
    -- Plugins werden automatisch aus lua/plugins/*.lua geladen
    spec = {
        { import = "plugins" },
    },

    -- Lazy.nvim Optionen
    defaults = {
        lazy = false,  -- Standardmäßig NICHT lazy loaden
        version = false,  -- Immer latest commit nutzen
    },

    -- UI Settings
    ui = {
        border = "rounded",  -- Abgerundete Fenster-Borders
        icons = {
            cmd = "⌘",
            config = "🛠",
            event = "📅",
            ft = "📂",
            init = "⚙",
            keys = "🗝",
            plugin = "🔌",
            runtime = "💻",
            source = "📄",
            start = "🚀",
            task = "📌",
            lazy = "💤 ",
        },
    },

    -- Performance
    performance = {
        rtp = {
            disabled_plugins = {
                "gzip",
                "matchit",
                "matchparen",
                "netrwPlugin",
                "tarPlugin",
                "tohtml",
                "tutor",
                "zipPlugin",
            },
        },
    },

    -- Checker (auto-update benachrichtigung)
    checker = {
        enabled = true,   -- Auto-check für Updates
        notify = false,   -- Keine Notifications (kann nervig sein)
    },

    -- Change detection
    change_detection = {
        enabled = true,   -- Auto-reload wenn Config geändert wird
        notify = false,   -- Keine Notifications
    },
})

-- Keybindings für lazy.nvim
vim.keymap.set("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy Plugin Manager" })
