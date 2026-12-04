#!/usr/bin/env bash
# Move every pinned Claude Code plugin marketplace (extraKnownMarketplaces
# with source.ref) to the current upstream HEAD and open one pull request
# that lists the upstream changes for review.
set -euo pipefail

file=home/.chezmoitemplates/claude-settings.json
branch=update/claude-marketplaces
body=$(mktemp)
trap 'rm -f "$body"' EXIT

# Paths whose changes can run code or change what gets installed: hooks,
# MCP/LSP servers, plugin and marketplace manifests (a marketplace entry can
# point a plugin at another repository), executables.
sensitive='(^|/)(hooks/|bin/|\.mcp\.json$|\.lsp\.json$|plugin\.json$|marketplace\.json$)'

{
    echo "Upstream changes of the pinned Claude Code plugin marketplaces."
    echo
    echo "> [!IMPORTANT]"
    echo "> Plugins run hooks and servers with your rights. Read the upstream"
    echo "> changes before merging. **Do not merge unread. Merge with a merge commit.**"
} >"$body"

while IFS=$'\t' read -r name repo old; do
    new=$(git ls-remote "https://github.com/$repo.git" HEAD | cut -f1)
    if [[ -z $new ]]; then
        echo "::warning::$name: could not read HEAD of $repo"
        continue
    fi
    [[ $new == "$old" ]] && continue

    tmp=$(mktemp)
    jq --indent 2 --arg m "$name" --arg ref "$new" \
        '.extraKnownMarketplaces[$m].source.ref = $ref' "$file" >"$tmp"
    mv "$tmp" "$file"

    # Backticks would break the code spans in the pull request text.
    files=$(gh api "repos/$repo/compare/$old...$new" --jq '.files[].filename' | tr -d '`')
    commits=$(gh api "repos/$repo/compare/$old...$new" --jq '.ahead_by')
    hits=$(grep -E "$sensitive" <<<"$files" || true)

    {
        echo
        echo "## $name"
        echo
        echo "\`$repo\`: \`${old:0:7}\` → \`${new:0:7}\`, $commits commits"
        echo "([compare](https://github.com/$repo/compare/$old...$new))"
        if [[ -n $hits ]]; then
            echo
            echo "> [!WARNING]"
            echo "> Changes to hooks, servers, manifests or executables:"
            sed 's/^/> - `/; s/$/`/' <<<"$hits"
        fi
        echo
        echo "<details><summary>Changed files</summary>"
        echo
        sed 's/^/- `/; s/$/`/' <<<"$files"
        echo
        echo "</details>"
        echo
        echo "After merging: \`chezmoi update\`, then"
        echo "\`claude plugin marketplace add $repo#$new\`"
    } >>"$body"
done < <(jq -r '.extraKnownMarketplaces // {} | to_entries[]
    | select(.value.source.source == "github" and .value.source.ref != null)
    | [.key, .value.source.repo, .value.source.ref] | @tsv' "$file")

# shellcheck source=.github/scripts/open-pr.sh
. "$(dirname "$0")/open-pr.sh"
open_pr "$branch" "chore(claude): update plugin marketplace pins" "$body" "$file"
