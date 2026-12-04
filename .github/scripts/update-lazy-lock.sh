#!/usr/bin/env bash
# Update the Neovim plugins with lazy.nvim in a throwaway environment and
# open one pull request with the new lazy-lock.json and a compare link per
# changed plugin.
set -euo pipefail

lock=home/dot_config/nvim/lazy-lock.json
branch=update/lazy-lock
body=$(mktemp)
work=$(mktemp -d)
trap 'rm -rf "$body" "$work"' EXIT

# Run nvim with the repository's config and empty data, state and cache
# directories, so nothing outside $work is read or written.
export XDG_CONFIG_HOME=$work/config XDG_DATA_HOME=$work/data
export XDG_STATE_HOME=$work/state XDG_CACHE_HOME=$work/cache
mkdir -p "$XDG_CONFIG_HOME"
cp -r home/dot_config/nvim "$XDG_CONFIG_HOME/nvim"

# lazy.nvim installs the locked versions on startup, updates them and writes
# the new lock file into the config directory.
nvim --headless "+Lazy! update" "+qa" >"$work/lazy.log" 2>&1 || {
    cat "$work/lazy.log"
    exit 1
}
cp "$XDG_CONFIG_HOME/nvim/lazy-lock.json" "$lock"

{
    echo "Plugin updates by \`:Lazy update\`."
    echo
    echo "> [!IMPORTANT]"
    echo "> Plugins run with your rights inside Neovim. Read the changes before"
    echo "> merging. **Do not merge unread. Merge with a merge commit.**"
    echo
    echo "| Plugin | Change |"
    echo "|--------|--------|"
} >"$body"

while IFS=$'\t' read -r name old new; do
    url=$(git -C "$XDG_DATA_HOME/nvim/lazy/$name" remote get-url origin 2>/dev/null || true)
    url=${url%.git}
    if [[ -z $old ]]; then
        change="new: \`${new:0:7}\`"
    elif [[ -z $new ]]; then
        change="removed"
    elif [[ $url == https://github.com/* ]]; then
        change="[\`${old:0:7}\` → \`${new:0:7}\`]($url/compare/$old...$new)"
    else
        change="\`${old:0:7}\` → \`${new:0:7}\`"
    fi
    echo "| $name | $change |" >>"$body"
done < <(jq -r -n --slurpfile a <(git show "HEAD:$lock") --slurpfile b "$lock" '
    ($a[0] // {}) as $a | ($b[0] // {}) as $b
    | ($a + $b | keys[]) as $k
    | select($a[$k].commit != $b[$k].commit)
    | [$k, ($a[$k].commit // ""), ($b[$k].commit // "")] | @tsv')

{
    echo
    echo "After merging: \`chezmoi update\`, then \`:Lazy restore\` in Neovim."
} >>"$body"

# shellcheck source=.github/scripts/open-pr.sh
. "$(dirname "$0")/open-pr.sh"
open_pr "$branch" "chore(nvim): update lazy-lock" "$body" "$lock"
