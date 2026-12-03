# Cheat sheet

The single reference for key bindings in these dotfiles.

- [Shell](#shell)
- [tmux](#tmux)
- [nvim](#nvim)

---

## Shell

The same keys work with and without ble.sh; rows marked *ble.sh* are extras
that only exist while ble.sh is active.

| Key                  | Action                                        |
|----------------------|-----------------------------------------------|
| `Ctrl+R`             | Search history (atuin; fzf without atuin)     |
| `↑` / `↓`            | History starting with what is typed (empty line: browse) |
| `Ctrl+T`             | Pick a file, insert its path (fzf)            |
| `Alt+C`              | Pick a directory and cd into it (fzf)         |
| `cmd **` + `Tab`     | fuzzy completion, e.g. `cd **`, `nvim **` (fzf) |
| `→` / `Ctrl+f`       | *ble.sh:* accept the grey suggestion          |
| `Enter`              | *ble.sh:* inserts a newline while the command is incomplete or spans several lines |
| `Ctrl+j`             | *ble.sh:* run the command anyway              |
| `dothelp`            | Quick reference for aliases and functions     |
| `dothelp keys [tmux]` | This cheat sheet (all, or one section)       |

Inside atuin: `Enter` runs the command, `Tab` puts it on the line for editing,
`Alt+1`…`Alt+9` pick the numbered entries, `Ctrl+R` cycles the filter
(global, host, session, directory).

---

## tmux

**Prefix = `Ctrl+a`** (press, release, then the key) · `Ctrl+a Ctrl+a` sends a real `Ctrl+a` to the shell

### Sessions

| Command / key    | Action                                   |
|------------------|------------------------------------------|
| `ta`             | Open the last session (else a new `main`) |
| `ta name`        | Open, create or switch to session `name` |
| `tmux ls`        | List sessions                            |
| `tmux kill-session -t name` | End a session                 |
| `Prefix d`       | Detach (keeps running)                   |
| `Prefix s`       | Choose a session                         |
| `Prefix $`       | Rename session                           |

Over SSH, the login shell attaches to tmux automatically
(skip with `ssh -t <host> 'NO_TMUX=1 exec bash -i'`).

### Windows (tabs)

| Key              | Action                        |
|------------------|-------------------------------|
| `Prefix c`       | New window                    |
| `Prefix 1`…`9`   | Jump to window                |
| `Prefix n` / `p` | Next / previous               |
| `Prefix l`       | Last used                     |
| `Prefix w`       | Overview of all windows       |
| `Prefix ,`       | Rename                        |
| `Prefix &`       | Close                         |

### Panes (splits)

| Key                | Action                            |
|--------------------|-----------------------------------|
| `Prefix %`         | Split right                       |
| `Prefix "`         | Split below                       |
| `Prefix ←↑↓→`      | Switch pane                       |
| `Prefix z`         | Zoom on/off                       |
| `Prefix x`         | Close pane                        |
| `Prefix q`         | Show numbers, press one to jump   |
| `Prefix Ctrl+←↑↓→` | Resize                            |
| `Prefix Space`     | Next layout                       |
| `Prefix !`         | Pane → own window                 |
| `Prefix Tab`       | Floating pane                     |

### Scrolling & copying

| Key                  | Action                           |
|----------------------|----------------------------------|
| `Prefix [` / wheel   | Copy mode                        |
| `Ctrl+u` / `Ctrl+d`  | Half page up / down              |
| `/` · `n` / `N`      | Search · next / previous         |
| `v` / `V`            | Select / select line             |
| `y`                  | Copy (→ system clipboard)        |
| `q`                  | Leave copy mode                  |
| `Prefix ]`           | Paste                            |
| `Shift` + mouse      | Terminal selection instead of tmux |

### Misc

| Key                | Action                  |
|--------------------|-------------------------|
| `Prefix ?`         | All key bindings        |
| `Prefix r`         | Reload config           |
| `Prefix :`         | Command prompt          |
| `Ctrl` + click     | Open link               |

### Claude Code markers

A window running Claude Code shows its state after the name:

| Icon  | State                                            |
|-------|--------------------------------------------------|
| cog   | Working (prompt sent, tool running)              |
| bell  | Waiting for you (permission prompt, question)    |
| check | Finished while you were elsewhere; cleared when you open the window |
| cross | Turn ended with an API error                     |

After `Esc` the cog or bell stays for about a minute, until Claude Code
reports the session idle.

The status line in Claude Code: model and effort (`○` low, `◑` medium,
`◕` high, `●` above high), session name, branch (`*` uncommitted changes, PR
number, tree icon in a linked worktree), lines added/removed; below the
context bar, prompt cache (bolt "bis HH:MM" warm until, snowflake "kalt"
cold), session cost, weekly limit with the Fable share and `↻` reset time.

---

## nvim

**Leader = `Space`** · `Leader ?` = all key bindings (which-key) · clipboard = system

Leader groups: `a` AI · `b` buffer · `e` explorer · `f` find · `g` git ·
`h` git hunk · `l` LSP · `r` REST · `s` split · `t` terminal · `u` UI toggles ·
`x` Trouble · `Tab` tabs · `F` fun

### Basics

| Key                     | Action                               |
|-------------------------|--------------------------------------|
| `i` / `a` / `o`         | Insert before / after cursor / new line |
| `Esc`                   | Back to normal mode (+ clear search highlight) |
| `v` / `V` / `Ctrl+v`    | Select / lines / block               |
| `Leader w`              | Save                                 |
| `Leader q` / `Leader Q` | Quit / quit all without saving       |
| `u` / `Ctrl+r`          | Undo / redo                          |
| `yy` / `dd` / `p`       | Copy / cut / paste line              |
| `.`                     | Repeat last change                   |

### Moving

| Key                   | Action                               |
|-----------------------|--------------------------------------|
| `w` / `b` / `e`       | Word forward / back / word end       |
| `0` / `^` / `$`       | Line start / first character / end   |
| `gg` / `G` / `42G`    | Top / bottom / line 42               |
| `Ctrl+d` / `Ctrl+u`   | Half page down / up (smooth)         |
| `%`                   | Matching bracket                     |
| `/text` · `n` / `N`   | Search · next / previous             |
| `*`                   | Search word under cursor             |
| `Ctrl+o` / `Ctrl+i`   | Jump back / forward                  |

### Text objects (with `d` `c` `y` `v`)

| Key              | Action                                   |
|------------------|------------------------------------------|
| `ciw`            | Replace word                             |
| `ci"` / `ci(`    | Replace inside quotes / parentheses      |
| `daf` / `vif`    | Delete function / select function body   |
| `ac` / `ic`      | Class                                    |
| `aa` / `ia`      | Parameter                                |
| `Ctrl+Space`     | Grow selection by syntax node (`Backspace` = shrink) |

### Editing

| Key                     | Action                               |
|-------------------------|--------------------------------------|
| `gcc` / `gc` (visual)   | Toggle comment                       |
| `ysiw"`                 | Surround word with `"`               |
| `cs"'`                  | Change `"` to `'`                    |
| `ds"`                   | Remove `"`                           |
| `J` / `K` (visual)      | Move lines down / up                 |
| `<` / `>` (visual)      | Indent (stays selected)              |
| `p` (visual)            | Replace without overwriting the register |
| `Leader ls` / `Leader lS` | Swap parameter right / left        |

### Files & search (Telescope)

| Key                 | Action                        |
|---------------------|-------------------------------|
| `Leader ff`         | Find file                     |
| `Leader fg`         | Search text in project        |
| `Leader fw`         | Search word under cursor      |
| `Leader fr`         | Recently opened               |
| `Leader fb`         | Open buffers                  |
| `Leader fp`         | Projects                      |
| `Leader ft`         | TODOs                         |
| `Leader fk`         | Search key bindings           |
| `Leader fh` / `fc`  | Help / commands               |
| `Leader fs` / `fS`  | Symbols in file / workspace   |
| `Ctrl+j` / `Ctrl+k` | Down / up in the list         |
| `Ctrl+q`            | Selection to quickfix list    |

### File tree (nvim-tree)

| Key             | Action                         |
|-----------------|--------------------------------|
| `Leader ee`     | Tree on/off                    |
| `Leader ef`     | Reveal current file            |
| `Leader ec` / `er` | Collapse / refresh tree     |
| `a` / `d` / `r` | New / delete / rename (in tree) |
| `i`             | File info (in tree)            |
| `]h` / `[h`     | Next / previous changed file (in tree) |
| `]d` / `[d`     | Next / previous file with diagnostics (in tree) |
| `g?`            | Help in tree                   |

### Buffers, splits, tabs

| Key                       | Action                       |
|---------------------------|------------------------------|
| `Leader bn` / `Leader bp` | Next / previous buffer       |
| `Leader bd`               | Close buffer                 |
| `Leader sv` / `Leader sh` | Split vertical / horizontal  |
| `Leader sx` / `Leader se` | Close split / equalize       |
| `Ctrl+h j k l`            | Move between splits          |
| `Ctrl+←↑↓→`               | Resize split                 |
| `Leader Tab n` / `Tab x`  | New / close tab              |
| `Leader Tab j` / `Tab k`  | Next / previous tab          |

### LSP & diagnostics

| Key                    | Action                        |
|------------------------|-------------------------------|
| `gd` / `gD`            | Definition / declaration      |
| `grr`                  | References                    |
| `gri`                  | Implementation                |
| `grt`                  | Type definition               |
| `grn` / `Leader lr`    | Rename                        |
| `gra` / `Leader la`    | Code action                   |
| `gO`                   | Symbols of the document       |
| `K`                    | Documentation                 |
| `Leader lf`            | Format                        |
| `Leader ld`            | Diagnostics of the line       |
| `Leader lq`            | Diagnostics to location list  |
| `Leader lwa` / `lwr`   | Add / remove workspace folder |
| `]d` / `[d`            | Next / previous diagnostic    |
| `Leader xx` / `xX`     | All / buffer diagnostics (Trouble) |
| `Leader xq` / `xl`     | Quickfix / location list (Trouble) |
| `]f` / `[f`            | Next / previous function start (`]F` `[F`: end) |
| `]c` / `[c`            | Next / previous class start (`]C` `[C`: end); in diff mode next / previous change |
| `]t` / `[t`            | Next / previous TODO          |

### Completion

| Key                    | Action                      |
|------------------------|-----------------------------|
| `Ctrl+Space`           | Open suggestions            |
| `Tab` / `Shift+Tab`    | Next / previous suggestion  |
| `Ctrl+j` / `Ctrl+k`    | Next / previous suggestion  |
| `Enter`                | Accept                      |
| `Ctrl+e`               | Cancel                      |
| `Ctrl+b` / `Ctrl+f`    | Scroll documentation up / down |

### Git

| Key                       | Action                       |
|---------------------------|------------------------------|
| `Leader gg`               | LazyGit                      |
| `Leader gf`               | Fugitive (`:Git`)            |
| `Leader gc` / `gs`        | Commits / status (Telescope) |
| `]h` / `[h`               | Next / previous change       |
| `Leader hp`               | Preview change               |
| `Leader hs` / `Leader hr` | Stage / reset change         |
| `Leader hS` / `Leader hR` | Stage / reset whole file     |
| `Leader hu`               | Undo last stage              |
| `Leader hd` / `Leader hD` | Diff against index / last commit |
| `Leader hb`               | Blame line                   |
| `Leader ub`               | Blame on/off                 |
| `Leader ud`               | Show deleted lines on/off    |

### Terminal

| Key                       | Action                        |
|---------------------------|-------------------------------|
| `Ctrl+\`                  | Terminal on/off               |
| `Leader tf`               | Floating terminal             |
| `Leader th` / `Leader tv` | Terminal below / right        |
| `Esc Esc`                 | Leave terminal mode (not in LazyGit); then `Ctrl+h j k l` to switch windows |

### AI

| Key                     | Action                                   |
|-------------------------|------------------------------------------|
| `Leader aa`             | AI chat on/off (visual: add selection)   |
| `Leader ac`             | New chat with Claude Code                |
| `Leader ag`             | New chat with Antigravity                |
| `Leader al`             | New chat with the local LLM (Ollama)     |
| `Leader ai`             | Inline edit (visual: selection only)     |
| `Leader ap`             | AI actions (prompt library)              |

In the chat buffer: `Enter` (normal mode) or `Ctrl+s` sends, `q` stops the
request, `Q` closes the chat, `gr` regenerates the last answer, `ga` changes
adapter/model, `?` shows all chat keys.

Reviewing a diff (inline edit or agent change):

| Key                       | Action                         |
|---------------------------|--------------------------------|
| `Leader ay` / `Leader aY` | Accept hunk / all hunks        |
| `Leader an` / `Leader aN` | Reject hunk / all hunks        |
| `]a` / `[a`               | Next / previous hunk           |
| `u`                       | Undo the last hunk decision    |
| `g1`                      | Always accept in this buffer   |
| `?`                       | Show diff keys                 |

Single hunks (`Leader ay` / `an`, `u`) work in inline diffs only.

### REST client (in `.http` files)

| Key             | Action                                       |
|-----------------|----------------------------------------------|
| `Leader rr`     | Run request under cursor                     |
| `Leader rc`     | Copy request as curl command                 |
| `Leader re`     | Select environment                           |
| `Leader rx`     | Cancel running request                       |
| `]r` / `[r`     | Next / previous request                      |
| `B` / `H` / `I` | Response window: body / headers / curl + timing |
| `F` / `q`       | Response window: jq filter / close           |

### UI toggles

| Key                | Action                            |
|--------------------|-----------------------------------|
| `Leader uz`        | Zen mode on/off                   |
| `Leader um`        | Markdown rendering on/off         |
| `Leader uc`        | Color highlighting on/off         |
| `Leader uy`        | System clipboard on/off (off over SSH) |
| `Leader ub` / `ud` | Git blame / deleted lines on/off  |
| `Leader un` / `uh` | Dismiss notifications / history   |

### Misc

| Key                | Action                            |
|--------------------|-----------------------------------|
| `Leader D`         | Dashboard                         |
| `Leader L` · `:Lazy` | Manage plugins                  |
| `:Mason`           | Manage LSP servers                |
| `Leader Fdd` / `Fdk` / `Fda` | Duck: hatch / cook / crab |
| `Leader Fml` / `Fms` / `Fmg` | Matrix rain / scramble / game of life |
