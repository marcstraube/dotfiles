-- AI in nvim with codecompanion.nvim.
--
-- Coding agents over the Agent Client Protocol run as separate processes and
-- bring their own tools, approvals and login:
--   claude_code  -> claude-agent-acp   (uses the Claude Code login)
--   antigravity  -> agy acp            (Google login of the Antigravity CLI)
-- A local LLM is reached over HTTP through Ollama:
--   ollama       -> $OLLAMA_HOST, or a local ollama server
--
-- Each one is enabled only when its command or server is available. Chat
-- defaults to Claude Code; inline edits default to Ollama (fast, local) and
-- fall back to Claude Code.
--
-- Rule files (CLAUDE.md, AGENTS.md, ~/.claude/CLAUDE.md, ...) are not sent
-- automatically: they may pull in any file through `@path` lines. The agents
-- read their own rule files; add them to a chat by hand with /rules.

local has_claude = vim.fn.executable("claude-agent-acp") == 1
local has_agy = vim.fn.executable("agy") == 1
local has_ollama = (vim.env.OLLAMA_HOST or "") ~= "" or vim.fn.executable("ollama") == 1

local chat_adapter = (has_claude and "claude_code") or (has_agy and "antigravity") or (has_ollama and "ollama") or nil
local inline_adapter = (has_ollama and "ollama") or (has_claude and "claude_code") or (has_agy and "antigravity") or nil

local keys = {
    { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI chat on/off" },
    { "<leader>aa", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "AI chat: add selection" },
    { "<leader>ai", ":CodeCompanion<cr>", mode = { "n", "v" }, desc = "AI inline edit" },
    { "<leader>ap", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI actions" },
}
if has_claude then
    table.insert(keys, { "<leader>ac", "<cmd>CodeCompanionChat adapter=claude_code<cr>", desc = "New chat: Claude Code" })
end
if has_agy then
    table.insert(keys, { "<leader>ag", "<cmd>CodeCompanionChat adapter=antigravity<cr>", desc = "New chat: Antigravity" })
end
if has_ollama then
    table.insert(keys, { "<leader>al", "<cmd>CodeCompanionChat adapter=ollama<cr>", desc = "New chat: local LLM" })
end

-- Warn once when OLLAMA_HOST points to another host over plain http: the
-- buffer and the prompt would cross the network unencrypted.
local function warn_plain_http()
    local url = vim.env.OLLAMA_HOST or ""
    if url == "" then
        return
    end
    local scheme, rest = url:match("^(%a[%w+.-]*)://(.*)$")
    if not scheme then
        rest = url
    end
    if scheme and scheme:lower() == "https" then
        return
    end
    local host = rest:match("^%[([^%]]+)%]") or rest:match("^([^:/]+)") or ""
    host = host:lower()
    if host == "localhost" or host == "::1" or host:match("^127%.") then
        return
    end
    vim.notify(
        "OLLAMA_HOST uses plain http to another host: code and prompts are sent unencrypted. Use https or an SSH tunnel.",
        vim.log.levels.WARN
    )
end

-- Pick a coding model from the Ollama server (name contains "coder"), else
-- the first one in alphabetical order. Inline edits need tool calling.
local function ollama_model(self)
    local models = require("codecompanion.adapters.http.ollama.get_models").choices(self, { async = false })
    local names = type(models) == "table" and vim.tbl_keys(models) or {}
    table.sort(names)
    for _, name in ipairs(names) do
        if name:lower():find("coder", 1, true) then
            return name
        end
    end
    return names[1] or ""
end

return {
    "olimorris/codecompanion.nvim",
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
    },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
    keys = keys,
    config = function()
        local adapters = require("codecompanion.adapters")
        if has_ollama then
            warn_plain_http()
        end

        require("codecompanion").setup({
            adapters = {
                acp = {
                    antigravity = function()
                        return adapters.extend("gemini_cli", {
                            name = "antigravity",
                            formatted_name = "Antigravity",
                            commands = {
                                default = { "agy", "acp" },
                                yolo = { "agy", "acp", "--dangerously-skip-permissions" },
                            },
                            defaults = {
                                auth_method = "oauth-personal",
                            },
                            env = {},
                        })
                    end,
                },
                http = {
                    ollama = function()
                        return adapters.extend("ollama", {
                            schema = {
                                model = { default = ollama_model },
                            },
                        })
                    end,
                },
            },
            interactions = {
                chat = {
                    adapter = chat_adapter,
                    -- q stops the request, Q closes the chat (default Ctrl+c
                    -- closes it, also in insert mode)
                    keymaps = {
                        close = false,
                        close_chat = {
                            modes = { n = "Q" },
                            index = 4,
                            callback = "keymaps.close",
                            description = "Close the chat buffer",
                        },
                    },
                },
                inline = {
                    adapter = inline_adapter,
                },
                -- Diff review: Leader a + y(es)/n(o), uppercase = all hunks;
                -- ]a/[a jump between changes. The defaults (ga, gr, g2, g3
                -- with nowait, {/}) shadow the LSP gr* keys while a diff is open.
                shared = {
                    keymaps = {
                        accept_hunk = { modes = { n = "<leader>ay" } },
                        accept_change = { modes = { n = "<leader>aY" } },
                        reject_hunk = { modes = { n = "<leader>an" } },
                        reject_change = { modes = { n = "<leader>aN" } },
                        next_hunk = { modes = { n = "]a" } },
                        previous_hunk = { modes = { n = "[a" } },
                    },
                },
            },
            rules = {
                opts = {
                    chat = { enabled = false },
                    inline = { autoload = false },
                },
            },
            display = {
                chat = {
                    window = {
                        layout = "vertical",
                        width = 0.45,
                    },
                },
            },
        })
    end,
}
