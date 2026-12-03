# Dotfiles – instructions for Claude Code

This repository is a **chezmoi source directory**. It is public.

## Layout

- `.chezmoiroot` contains `home`: only `home/` is installed into `~`.
  `README.md`, `CLAUDE.md`, `docs/` and `.githooks/` stay in the repository.
- chezmoi names: `dot_x` → `.x`, `executable_` sets mode 755, `create_` writes
  a file once and never overwrites it, `*.tmpl` is a template,
  `.chezmoiscripts/run_*` are setup scripts (`once`, `onchange` or every apply),
  `modify_x` is a script that gets the current file on stdin and prints the new one,
  `.chezmoitemplates/` holds template parts that are never installed.
- `home/.chezmoi.toml.tmpl` generates the chezmoi config: `mode = "symlink"`,
  `umask = 0o077`, `sourceDir` = clone location. Do not use `private_`: the
  umask covers permissions, and `private_` files would be copied instead of
  symlinked.
- `home/.chezmoiignore` is a template: it leaves targets out per distribution
  and per machine profile (`profile` = `workstation` or `server`, asked by
  `chezmoi init`). Server-side, desktop and AI parts are ignored.
- `home/.chezmoidata/packages.yaml` is the single list of tool dependencies,
  one list per distribution (`arch`, `el`; picked by
  `.chezmoitemplates/distro`), fields `bin`/`path`, `pkg`, `optional` + `for`,
  `needed_by`, `aur`/`epel`, `workstation` (not checked on servers).

## Symlinks and copies

Plain files are symlinks from `~` into `home/`, so editing either edits the
repository. Templates, `executable_` and `create_` files are **copies**: change
them in `home/` and run `chezmoi apply`. A file that programs rewrite at
runtime (e.g. `mkalias` → `99-custom-aliases`) must be a copy.

`~/.claude/settings.json` is a `modify_` script: the managed keys in
`home/.chezmoitemplates/claude-settings.json` are deep-merged over the live file
with jq. Change managed settings in that file; never copy the live file back into
the repository, it holds machine-local data (permissions, paths).

## Rules

- **No private data.** Never put hostnames, internal domains, IP addresses,
  usernames, home paths, e-mail addresses, server endpoints, passwords, tokens
  or keys into tracked files, comments, docs or commit messages. Values that
  differ per machine come from chezmoi data (`chezmoi.toml`); secrets from
  KeePassXC template functions.
- **Degrade gracefully.** Every feature checks for its tool (`command -v`,
  `[[ -f … ]]`) and stays silent without it, so the configuration works on
  minimal systems and servers. Add new tools to `packages.yaml`.
- **Templates only when needed.** Prefer runtime checks; use a template only
  for differences that cannot be detected.
- **Keys are documented once**, in `docs/cheatsheet.md`. Update it together
  with any key binding change.
- Keep changes in this repository. System-wide configuration from other
  tooling is out of scope.

## Testing

- `chezmoi diff` and `chezmoi apply --dry-run --verbose` before applying.
- Try changes without touching `~`:
  `chezmoi --source <repo> --destination <tmpdir> apply --exclude scripts`.
- Render a script template: `chezmoi execute-template < home/.chezmoiscripts/<file>`.
- `.githooks/pre-push` runs `bash -n` and `shellcheck` on shell files
  (including `.github/scripts/`) and rendered script templates and rejects raw
  Private Use Area characters; run it before pushing.

## Git

- Plain `git` in this repository.
- Commit format `type(scope): message`; types `feat`, `fix`, `chore`,
  `refactor`, `docs`; scopes `bash`, `claude`, `chezmoi`, `ci`, `ghostty`, `git`, `nvim`,
  `starship`, `tmux` (`docs` may go without a scope).
- Commits are GPG-signed. Show the diff and message before committing.

## Unicode / Nerd Font rules

The Write tool **strips BMP Private Use Area characters** (U+E000–U+F8FF), which
includes Powerline separators and Nerd Font icons. Write them as escapes:

```toml
# Correct (TOML, double-quoted string):
format = "[\ue0b0](fg:cyan bg:green)"
```

```bash
# Correct (bash ANSI-C quoting):
icon=$'\uf013'
```

Key codepoints used in `starship.toml`:
- `\ue0b0` Powerline right triangle · `\ue0b4` right semicircle ·
  `\ue0b6` left semicircle · `\ue0c4` pixelated transition
- `\ue0a0` Git branch · `\ue718` Node.js · `\ue73c` Python · `\ue73d` PHP ·
  `\ue7a8` Rust · `\ue61e` C · `\uf017` clock
