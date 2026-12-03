# ============================================================================
# ble.sh Configuration (0.4+)
# ============================================================================
# Sourced during "source ble.sh --noattach" — vi keymap not loaded yet.
# Vi-specific settings (cursor, mode indicator) go in ~/.bashrc after ble-attach.

# Bail out on ble.sh < 0.4 (Arch repo ships 0.3.4; AUR blesh-git is 0.4+).
# Without this, ble-face / new bleopts / blehook spam errors at every shell start.
# ble.sh encoding: major*10000 + minor*100 + patch (0.4.0 = 400)
if ((${_ble_version:-0} < 400)); then
    return 0
fi

# --- Syntax Highlighting ---
# Normal ANSI slots only (teal, navy, purple, brown = 6, 4, 5, 1): ble.sh maps
# cyan/yellow/blue/magenta/red to the bright slots 9-14, which light palettes
# make too pale to read on a white background. fg=242 is a fixed mid grey.
ble-face -s syntax_default           none   # terminal foreground
ble-face -s syntax_command           'fg=teal'
ble-face -s syntax_quoted            'fg=green'
ble-face -s syntax_escape            'fg=purple'
ble-face -s syntax_error             'fg=brown,underline'
ble-face -s syntax_varname           'fg=purple'
ble-face -s syntax_comment           'fg=242,italic'
ble-face -s syntax_glob              'fg=purple,bold'
ble-face -s command_builtin          'fg=navy'
ble-face -s command_alias            'fg=teal'
ble-face -s command_function         'fg=teal,bold'
ble-face -s command_keyword          'fg=navy,bold'
ble-face -s command_file             'fg=green'
ble-face -s command_directory        'fg=teal,underline'
ble-face -s filename_directory       'fg=teal,underline'
ble-face -s filename_executable      'fg=green,bold'
ble-face -s filename_link            'fg=purple'

# --- Autosuggestions ---
ble-face -s auto_complete            'fg=242'
bleopt complete_auto_delay=100

# --- Completion ---
bleopt complete_menu_filter=1
bleopt complete_ambiguous=1

# --- Highlighting ---
bleopt highlight_syntax=1
bleopt highlight_filename=1

# --- Misc ---
bleopt prompt_eol_mark=
bleopt exec_errexit_mark=

# Transient prompt — collapse previous prompts after command execution
bleopt prompt_ps1_transient=trim
# Finished lines: time as plain text (\A = HH:MM, bold normal cyan, \uf017
# clock icon) plus the starship character; plain "$" without starship.
if command -v starship &>/dev/null; then
    bleopt prompt_ps1_final=$'\\[\\e[1;36m\\]\uf017 \\A\\[\\e[0m\\] $(starship module character)'
else
    bleopt prompt_ps1_final=$'\\[\\e[1;36m\\]\\A\\[\\e[0m\\] \\$ '
fi
# Drop the right prompt from finished lines: they stay short, so the terminal
# does not re-wrap them when the window is resized.
bleopt prompt_rps1_transient=1

# --- Vi keymap: Enter accepts when syntax is complete, otherwise newline ---
blehook/eval-after-load keymap_vi '
    ble-bind -m vi_imap -f C-m  "accept-line syntax"
    ble-bind -m vi_imap -f RET  "accept-line syntax"
    ble-bind -m vi_nmap -f C-m  "accept-line syntax"
    ble-bind -m vi_nmap -f RET  "accept-line syntax"
    # Up/Down: search history by the typed prefix, like ~/.inputrc does
    # without ble.sh; on an empty line they browse the history as usual.
    ble-bind -m vi_imap -f up   "history-search-backward hide-status:immediate-accept:empty=history-move:point=end"
    ble-bind -m vi_imap -f down "history-search-forward hide-status:immediate-accept:empty=history-move:point=end"
'
