# Bash

Modular Bash configuration: `~/.bashrc` sources every file in `~/.bashrc.d/`
in numerical order. Key bindings and aliases at a glance: [cheat sheet](cheatsheet.md)
and `dothelp` in the shell; `dothelp keys` shows the cheat sheet and
`dothelp docs bash` this page.

## Files

```
~/.bashrc.d/
├── 00-tmux             # tmux auto-attach on SSH, `ta` session helper
├── 01-environment      # Editor, browser, PATH, XDG dirs, GPG/SSH agent, fzf defaults
├── 02-history          # History settings
├── 03-options          # Shell options
├── 04-secrets          # sops + age helpers
├── 05-banner           # Welcome banner (pending updates from checkupdates.timer)
├── 06-direnv           # direnv hook
├── 10-aliases-basic    # ls, cd, cp, safety flags
├── 11-aliases-modern   # eza, bat, ripgrep, fd, zoxide, dust, duf, btop, procs
├── 12-aliases-git      # Git aliases
├── 13-aliases-nvim     # Neovim aliases
├── 20-functions        # extract, compress, mkcd, fuzzy helpers, notes, mkalias, dotup
├── 21-dothelp          # `dothelp` quick reference
├── 30-nvm              # Node Version Manager, lazy loaded
├── 31-lmstudio         # LM Studio CLI in PATH (if installed)
├── 32-ollama          # OLLAMA_HOST from chezmoi data (only if set)
├── 40-completion       # bash-completion, git, fzf key bindings
├── 41-socket           # Socket CLI completion (if installed)
├── 42-atuin            # atuin history (if installed), after fzf so it keeps Ctrl+R
├── 50-prompt           # Starship prompt (plain fallback without it)
└── 99-custom-aliases   # Your aliases from mkalias/rmalias (created once, not tracked)
```

Every module checks whether its tool is installed and stays silent otherwise,
so the configuration works on a minimal system. Missing packages are reported
by `chezmoi apply`; see [`packages.yaml`](../home/.chezmoidata/packages.yaml).

## Features

**Modern tools, auto-detected.** When installed they replace the classics:
`eza` → `ls`, `bat` → `cat`, `ripgrep` → `grep`, `fd` → `find`,
`zoxide` → `cd`, `dust` → `du`, `duf` → `df`, `btop` → `top`, `procs` → `ps`.

**fzf integration.** `Ctrl+R` history (atuin if installed), `Ctrl+T` files,
`Alt+C` directories, plus `fcd` (fuzzy cd), `fe` (fuzzy edit) and
`gcof` (fuzzy branch checkout).

**Readline (`~/.inputrc`), on every system.** vi mode with the cursor showing
the mode, case-insensitive completion that lists matches on the first `Tab`,
and `↑`/`↓` searching the history for lines that start with what is typed.
ble.sh, when active, uses the same `↑`/`↓` behavior.

**Prompt.** Starship shows one chain: OS, user, host, directory, then a
green segment with the git branch and status, language versions (when the
directory has matching files) and the time. With ble.sh, command duration
and a disk warning appear on the right, and finished prompts shrink to the
time and `❯`.

**ble.sh, when installed (0.4 or later).** Syntax highlighting, grey
suggestions from the history (`→` accepts) and the transient prompt; see
[`blesh/init.sh`](../home/dot_config/blesh/init.sh).

**SSH agent.** Where gpg-agent has `enable-ssh-support` in its
`gpg-agent.conf`, it provides the SSH keys (e.g. from an OpenPGP token).
Elsewhere `SSH_AUTH_SOCK` stays as the system set it, and in an SSH session
an agent forwarded with `ssh -A` is kept. After a reconnect to a running
tmux session, shells switch to the new forwarded agent by themselves: before
the next command where bash-preexec or ble.sh is loaded, else from the next
prompt on.

**Servers behind a jump host.** Prefer `ProxyJump` over `ssh -A` to the jump
host and a second `ssh` from there:

```
# ~/.ssh/config
Host target-*
    ProxyJump jumphost
```

`ssh target-1` then connects through the jump host, the key never leaves
your machine, and tmux runs on the target. With `ssh -A`, anyone with root
on the jump host can use your agent while you are connected. `ProxyJump`
needs `AllowTcpForwarding` on the jump host.

**Safety.** `rm -I`, `cp -i`, `mv -i`, and `--preserve-root` for
`chmod`/`chown`/`chgrp`.

**Fast startup.** nvm loads on the first use of `node`, `npm`, `npx` or `nvm`.

**Persistent custom aliases.**

```bash
mkalias <name> "<command>"   # stored in ~/.bashrc.d/99-custom-aliases
rmalias <name>
```

**Dotfiles updates.** `dotup` fetches the repository, shows the new commits,
fast-forwards to them, runs `chezmoi apply`, adds Claude Code marketplaces
again whose pinned commit changed and runs `:Lazy restore` in Neovim. It stops
on uncommitted changes, a diverged branch or untracked files in the way. The login banner shows how many
new commits the hourly `dotfiles-check.timer` found.

## Examples

```bash
extract archive.tar.gz          # any archive format
compress backup.tar.gz folder/
mkcd build                      # mkdir + cd
...                             # cd ../..
note "Call back at 3pm"         # append to today's note in ~/notes/
note                            # open today's note in nvim
gcb feature/x && ga . && gcs "feat: x" && gp
```

## Customization

- **Own module:** add a file with a free number, e.g. `60-local`. Later files
  override earlier ones.
- **Disable a module:** add it to `home/.chezmoiignore` in your copy of the
  repository, e.g. `.bashrc.d/11-aliases-modern`, and delete it once from
  `~/.bashrc.d/`; chezmoi stops managing ignored files but does not remove them.
- **Reload:** `exec bash`.

Files in `~/.bashrc.d/` are symlinks into the repository, so edits land there
directly; new files are tracked with `chezmoi add`.

## Troubleshooting

- **Slow startup:** `time bash -ic exit` should stay well below half a second.
- **A command or alias is missing:** run `chezmoi apply` and install what it
  reports.
- **Plain prompt instead of Starship:** Starship is not installed.

## Resources

[Starship](https://starship.rs/) ·
[fzf](https://github.com/junegunn/fzf/wiki) ·
[Atuin](https://docs.atuin.sh/) ·
[Bash manual](https://www.gnu.org/software/bash/manual/)
