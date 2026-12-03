# Neovim

Neovim configuration with LSP, Treesitter, Telescope, Git integration and AI
assistants, managed by lazy.nvim. All key bindings: [cheat sheet](cheatsheet.md#nvim)
or `Leader ?` inside nvim.

## Overview

| Area         | Plugins |
|--------------|---------|
| LSP          | mason.nvim, nvim's built-in LSP client |
| Completion   | nvim-cmp, LuaSnip, friendly-snippets |
| Syntax       | nvim-treesitter (main branch API), textobjects |
| Finding      | Telescope (+ fzf-native), project.nvim, todo-comments |
| Files        | nvim-tree |
| Git          | gitsigns, LazyGit, Fugitive |
| UI           | lualine, bufferline, which-key, noice, nvim-notify, alpha dashboard |
| Editing      | autopairs, nvim-surround, Comment.nvim, vim-sleuth, Trouble |
| Terminal     | toggleterm |
| AI           | codecompanion.nvim with Claude Code and Antigravity (ACP), Ollama |
| Extras       | render-markdown, req.nvim (REST), colorizer, zen-mode + twilight, neoscroll, indent-blankline, duck, cellular-automaton |

**Language servers** installed automatically through Mason: Lua, PHP
(intelephense), TypeScript/JavaScript, Python (pyright), C/C++ (clangd), SQL,
CSS, HTML, JSON.

## First launch

On the first start lazy.nvim installs itself and all plugins, Treesitter
builds its parsers and Mason installs the language servers. Wait until it is
done, then restart nvim.

The first launch needs these tools; `chezmoi apply` reports the missing ones:

- `git` and access to GitHub (lazy.nvim, plugins, parsers)
- `tree-sitter-cli` to build Treesitter parsers
- `npm` (system package; the lazy-loaded nvm in the shell is not visible to
  nvim) and `unzip` for the language servers Mason installs
- `make` and a C compiler for telescope-fzf-native and LuaSnip
- optional: `ripgrep` for live grep, `lazygit` for `Leader gg`, a Nerd Font
  for icons

The plugins need nvim 0.12 or later. Older versions (e.g. EPEL on EL9) start
with options and keymaps only and show a one-line notice. Without git,
without network access, or without `lua/plugins/`, nvim starts the same way
and fetches nothing. The `server` profile (see the
[README](../README.md#install)) leaves `lua/plugins/` out for that reason; on
a machine switched to it later, delete `~/.config/nvim/lua/plugins` once,
since chezmoi stops managing ignored files but does not remove them.

## Colors

Catppuccin Mocha by default. When [hyprdsktp](../README.md#theming) provides a
`hyprdsktp` colorscheme, it is loaded on top. Tokyonight and Kanagawa are
available as alternatives in `lua/plugins/colorscheme.lua`.

## AI

`lua/plugins/ai.lua` sets up codecompanion.nvim with coding agents over the
[Agent Client Protocol](https://agentclientprotocol.com) and a local LLM
through Ollama. Agents run their own tools; whether they ask before reading
or changing files depends on the agent's own permission settings. Each
adapter is enabled only when its command or server is available:

| Adapter       | Needs                                  | Login                 |
|---------------|----------------------------------------|-----------------------|
| `claude_code` | `claude-agent-acp` (AUR)               | Claude Code login     |
| `antigravity` | `agy` from `antigravity-cli` (AUR)     | Antigravity CLI login |
| `ollama`      | `OLLAMA_HOST` or a local `ollama`      | none                  |

`OLLAMA_HOST` comes from the Ollama URL asked by `chezmoi init`
(`~/.bashrc.d/32-ollama`). The model is picked from the server: the first
one with "coder" in its name, else the first one. Inline edits need a model
with tool calling. Reach a server on another machine over https or an SSH
tunnel; with plain http to another host nvim warns once, because code and
prompts would cross the network unencrypted.

Rule files (`CLAUDE.md`, `AGENTS.md`, `~/.claude/CLAUDE.md` and the files they
include with `@path`) are not sent automatically. The agents read their own;
add one to a chat by hand with `/rules`.

Chat defaults to Claude Code. Inline edits default to Ollama and fall back to
Claude Code. In both, `ga` switches adapter and model.

## Extras

- **Markdown** is rendered inside the buffer (render-markdown).
- **REST client** (req.nvim): open a `.http` or `.rest` file and run the
  request under the cursor with curl. Variables come from `@name = value`
  lines, `http-client.env.json` / `http-client.private.env.json` and `.env`,
  searched upward from the file. Request files cannot run scripts; `< ./file`
  bodies and `{{$processEnv NAME}}` are sent, so read foreign files before
  running them. Example: [`examples/rest-example.http`](examples/rest-example.http).
- **Zen mode** hides everything but the code and dims inactive parts.
- **Colorizer** shows color codes like `#FF0000` in their color.
- **Smooth scrolling** for `Ctrl+d/u/b/f` and `zt`/`zz`/`zb`.
- **Fun:** a rubber duck that walks over your code, and Matrix rain or
  Game of Life on the current buffer (any key stops the animation).

## Plugins and tools

| Command     | Action |
|-------------|--------|
| `:Lazy`     | Plugin manager (`:Lazy sync` updates) |
| `:Mason`    | Language servers and tools |
| `:TSUpdate` | Update Treesitter parsers |
| `:LspInfo`  | Active language servers |

Plugin versions are pinned in `lazy-lock.json`. Commit it after `:Lazy update`
so every machine gets the same versions. On the other machines run
`:Lazy restore` after `chezmoi update`: it installs exactly the locked
versions, while `:Lazy update` would fetch newer ones.

## Layout

```
~/.config/nvim/
├── init.lua
├── lazy-lock.json
└── lua/
    ├── core/           # options, keymaps, lazy.nvim bootstrap
    └── plugins/        # one file per topic: lsp, cmp, treesitter, telescope,
                        # git, ui, editing, extras, ai, ...
```

New plugins go into a new or existing file in `lua/plugins/`.

## Troubleshooting

- **Plugins missing or broken:** `:Lazy sync`, then restart.
- **No LSP features:** `:Mason` (server installed?) and `:LspInfo` (attached?).
- **Treesitter errors:** check that `tree-sitter-cli` is installed, then `:TSUpdate`.
- **AI chat fails:** `:checkhealth codecompanion`, then `claude auth status`
  (Claude Code), `agy` once in a terminal to log in (Antigravity) or
  `echo $OLLAMA_HOST` (Ollama). `gd` in the chat buffer opens the debug window.
- **REST request fails:** the file must end in `.http`, and `curl` must be installed.
