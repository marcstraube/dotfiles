# Dotfiles

Personal dotfiles for Arch Linux, managed with [chezmoi](https://www.chezmoi.io/).
Arch Linux is the only tested platform; the shell, tmux and prompt parts are
meant to work on Rocky Linux 9 and later servers as well.

**Key bindings at a glance: [cheat sheet](docs/cheatsheet.md)**

- **Bash** – modular configuration that runs on a bare system and enables more
  features for every tool that is installed ([docs](docs/bash.md))
- **Neovim** – LSP, Treesitter, Telescope, Git and AI integration ([docs](docs/nvim.md))
- **tmux**, **Starship**, **Ghostty**, **atuin**, **ble.sh**
- **Claude Code** – status line and a hook that shows the session state in tmux

## Install

```bash
sudo pacman -S --needed chezmoi
chezmoi init marcstraube    # clone into ~/.local/share/chezmoi
chezmoi diff                # review what would change in ~
chezmoi apply
```

To keep the repository somewhere else, clone it there and point chezmoi at it:

```bash
git clone https://github.com/marcstraube/dotfiles.git ~/src/dotfiles
chezmoi init --source ~/src/dotfiles --apply
```

`chezmoi init` asks once for your Git name, e-mail and signing key (leave the
key empty to commit unsigned), for the URL of an Ollama server (leave it
empty without one), for the machine profile and whether to check hourly for
new dotfiles commits (default: yes on workstations, see
[Daily use](#daily-use)); the answers stay in the local chezmoi config.

| Profile       | Installs |
|---------------|----------|
| `workstation` | everything |
| `server`      | shell, tmux, prompt, git, atuin, ble.sh and the nvim core without plugins; leaves out Claude Code, Ghostty, nvim plugins, LM Studio, Ollama and the update timers |

For unattended setups pass the answers as flags, e.g.
`chezmoi init --promptChoice "Machine profile=server" ...`, or write
`profile = "server"` into the `[data]` table of `~/.config/chezmoi/chezmoi.toml`
beforehand. Switching a machine to `server` later stops chezmoi from managing
those files but does not delete them.
`chezmoi apply` asks before it overwrites a file that differs. Missing packages
are reported after the apply (see [Dependencies](#dependencies)).

## Daily use

Most files in `~` are **symlinks into the repository**: editing
`~/.config/nvim/init.lua` edits the repository directly. Commit and push from
the repository as usual.

| Command                   | Action |
|---------------------------|--------|
| `chezmoi status` / `diff` | What differs between the repository and `~` |
| `chezmoi apply`           | Bring `~` in line with the repository, run setup scripts |
| `dotup`                   | Show and pull new commits, apply, update Claude Code marketplaces and nvim plugins |
| `chezmoi update`          | `git pull` + apply (on other machines) |
| `chezmoi add <file>`      | Start tracking a file |
| `chezmoi cd`              | Shell in the repository |
| `chezmoi doctor`          | Check the setup |

`dotup` stops without changing anything when the repository has
uncommitted changes, local commits that diverge from upstream or untracked
files the new commits would overwrite. The login
banner shows `Dotfiles: N new commits` when the hourly check found some.

Some files are **copies** instead of symlinks: templates (`*.tmpl`),
executable scripts (`executable_*`) and files created only once
(`create_*`). Change those in the repository, then run `chezmoi apply`.

`~/.gitconfig` is such a template. Change git settings there instead of with
`git config --global`, which would only edit the installed copy.

`~/.claude/settings.json` is **merged** instead: the keys in
[`home/.chezmoitemplates/claude-settings.json`](home/.chezmoitemplates/claude-settings.json)
are written into it on every apply, everything else Claude Code stores there
(permissions, plugins enabled on one machine, ...) stays local.

Third-party plugin marketplaces in that file are pinned to a commit (`ref`
with the full SHA; needs Claude Code 2.1.324 or later), because plugins can
run hooks with your rights. To update one, read the upstream changes since the
pinned commit, put the new SHA into `ref` (the weekly update pull request does
this, see [Update pull requests](#update-pull-requests)), run `chezmoi apply`,
then `claude plugin marketplace add <owner>/<repo>#<sha>`. Until then the plugins of
that marketplace do not load, because the added marketplace no longer matches
the setting; `claude plugin marketplace update` stays on the pinned commit.
The official Anthropic marketplace cannot be pinned this way.

Plugins for an application (clangd, PhpStorm, Obsidian) are added only where
that application is on `PATH` at `chezmoi apply`; the list is in
[`home/dot_claude/modify_settings.json.tmpl`](home/dot_claude/modify_settings.json.tmpl).
A plugin added earlier stays enabled after its application is removed.

## Dependencies

[`home/.chezmoidata/packages.yaml`](home/.chezmoidata/packages.yaml) lists
every tool the dotfiles use, with one list for Arch Linux (`arch`) and one for
RHEL 9+ and its rebuilds such as Rocky Linux (`el`). Other systems are not
checked.

- **required** – used without a check; reported on every `chezmoi apply`
- **optional** – features switch on when the tool is installed; listed on the
  first apply and whenever the list changes
- **needed_by** – required only when another tool is installed
- **aur** – installed with an AUR helper (`paru` or `yay`)
- **epel** – needs the EPEL repository (`sudo dnf install epel-release`)

Nothing is installed automatically; the report includes the install command
(`pacman` or `dnf`). Tools missing from the EL repositories (starship, eza,
direnv, ...) are not listed there; the dotfiles work without them.

ble.sh is used from version 0.4, which so far only `blesh-git` provides;
older versions are skipped and bash-preexec provides the hooks instead.

**Installing tools outside the package manager.** Many installer scripts
append to `~/.bashrc`, which is a symlink into this repository. Prefer
release archives unpacked into `~/.local/bin` (on `PATH` via
`01-environment`). For atuin, skip `setup.atuin.sh`: it writes into
`~/.bashrc` and may set up hooks for other tools; `42-atuin` already starts
atuin. On EL9 take the `x86_64-unknown-linux-musl` archive, the gnu build
needs a newer glibc.

## Setup scripts

`chezmoi apply` also runs the scripts in
[`home/.chezmoiscripts/`](home/.chezmoiscripts):

| Script | Runs | Action |
|--------|------|--------|
| `10-git-hooks` | once | Use the repository's `.githooks/` (pre-push lint) |
| `20-check-packages` | every apply | Report missing required packages |
| `21-optional-packages` | when the list changes | Report missing optional packages |
| `30-systemd-user-timers` | when a unit changes | Enable the installed user timers in `~/.config/systemd/user/` |

Two timers feed the login banner (`05-banner`) every hour:

- `checkupdates.timer` counts pending package updates; it needs
  `checkupdates` from `pacman-contrib`, so
  [`home/.chezmoiignore`](home/.chezmoiignore) leaves it out on other
  systems. Add `.config/systemd/user/checkupdates.*` there to leave it out on
  Arch as well; the script then skips it.
- `dotfiles-check.timer` fetches the repository and counts the new upstream
  commits (`~/.local/bin/dotfiles-check`; GitHub over HTTPS, so an SSH key on
  a hardware token is not needed). It only fetches; `dotup` brings them in.
  Installed when `chezmoi init` was answered with yes.

`~/.bashrc.d/99-custom-aliases` is created once for `mkalias`/`rmalias` and
never overwritten.

## Update pull requests

[`.github/workflows/update-pins.yml`](.github/workflows/update-pins.yml) runs
every Monday (or by hand from the Actions tab) and keeps up to two pull
requests open:

- **Claude Code plugin marketplaces** – moves each pinned `ref` to the
  upstream HEAD; the pull request links the upstream changes and warns about
  changed hooks, servers, manifests and executables.
- **Neovim plugins** – runs `:Lazy update` with the repository's config in a
  clean environment; the pull request links the changes of every plugin.

Nothing is merged automatically. Read the changes, then merge with
**Create a merge commit**. `main` accepts only signed commits: the workflow
creates its commit through the GitHub API, which signs it, and GitHub signs
the merge commit; squash and rebase are blocked for pull requests you did not
open. Afterwards run `chezmoi update` and the steps listed in the pull
request. The workflow needs *Allow GitHub Actions to create and approve pull
requests* in the repository settings (Actions → General).

## Theming

Every themed tool ships static default colors and works on its own. A desktop
theming tool can provide runtime overrides, which are picked up through
optional includes:

| Tool    | Override |
|---------|----------|
| Ghostty | `config-file = ?theme-hyprdsktp` |
| tmux    | `source-file -q ~/.config/tmux/theme.conf` |
| Neovim  | `hyprdsktp` colorscheme, if present |
| fzf     | `FZF_DEFAULT_OPTS_FILE=~/.config/fzf/hyprdsktp`, if present |

Starship, the Claude Code status line, atuin and fzf (without a theme file)
use the terminal's ANSI palette and follow whatever colors the terminal has.

## Repository layout

```
.
├── home/                   # everything chezmoi installs into ~ (see .chezmoiroot)
│   ├── .chezmoi.toml.tmpl  # chezmoi config: symlink mode, umask 077
│   ├── .chezmoidata/       # data for templates and scripts (packages.yaml)
│   ├── .chezmoiignore      # targets left out per system and profile (template)
│   ├── .chezmoitemplates/  # shared template parts (Claude Code settings, distro)
│   ├── .chezmoiscripts/    # setup scripts run by chezmoi apply
│   ├── dot_bashrc, dot_bashrc.d/, dot_inputrc
│   ├── dot_claude/
│   ├── dot_gitconfig.tmpl
│   ├── dot_local/bin/      # dotfiles-check (hourly update check, used by dotup)
│   └── dot_config/         # atuin, blesh, ghostty, nvim, starship, systemd, tmux
├── docs/                   # documentation and the cheat sheet
├── .githooks/pre-push      # bash -n + shellcheck (also on rendered templates), raw PUA check
├── .github/                # weekly update pull requests (workflow + scripts)
└── CLAUDE.md               # instructions for Claude Code in this repository
```

## Using parts without chezmoi

Files can be copied by hand; drop the chezmoi prefixes from the names
(`dot_bashrc` → `.bashrc`, `executable_x` → `x`, `create_x` → `x`).
Files ending in `.tmpl` are templates: render them with
`chezmoi execute-template < file` or replace the `{{ … }}` parts yourself
before using them, e.g. `32-ollama.tmpl` → `32-ollama`.

## Commits

Commits follow `type(scope): message` with the scopes `bash`, `claude`,
`chezmoi`, `ci`, `ghostty`, `git`, `nvim`, `starship` and `tmux`. The pre-push hook lints all shell
files; install `shellcheck` to get more than `bash -n`.

## License

[MIT](LICENSE)
