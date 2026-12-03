#!/usr/bin/env bash
# Commit the given files to a fixed update branch and open or refresh one
# pull request for it. Sourced by the update scripts.
#
# open_pr <branch> <title> <body-file> <file>...
# Needs GH_TOKEN. The branch is rebuilt from main on every run and
# force-pushed, so the pull request always shows the latest update only.
# Without changes an open pull request for the branch is closed.

open_pr() {
    local branch=$1 title=$2 body=$3
    shift 3

    local pr
    pr=$(gh pr list --head "$branch" --state open --json number --jq '.[0].number // empty')

    if git diff --quiet -- "$@"; then
        echo "No changes."
        if [[ -n $pr ]]; then
            gh pr close "$pr" --delete-branch \
                --comment "Closed: main is up to date with upstream."
        fi
        return 0
    fi

    git switch --quiet -C "$branch"
    git add -- "$@"
    git -c user.name="github-actions[bot]" \
        -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
        commit --quiet -m "$title"
    git push --quiet --force origin "$branch"

    if [[ -n $pr ]]; then
        gh pr edit "$pr" --title "$title" --body-file "$body"
        echo "Updated pull request #$pr."
    else
        gh pr create --base main --head "$branch" --title "$title" --body-file "$body"
    fi
}
