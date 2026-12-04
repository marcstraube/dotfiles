#!/usr/bin/env bash
# Commit the given files to a fixed update branch and open or refresh one
# pull request for it. Sourced by the update scripts.
#
# open_pr <branch> <title> <body-file> <file>...
# Needs GH_TOKEN and GITHUB_REPOSITORY. The branch is reset to the checked
# out commit (main) on every run, so the pull request always shows the latest
# update only. The commit is created through the GitHub API, which signs it:
# main accepts only signed commits. Without changes an open pull request for
# the branch is closed.

open_pr() {
    local branch=$1 title=$2 body=$3
    shift 3
    local repo=${GITHUB_REPOSITORY:?}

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

    local base
    base=$(git rev-parse HEAD)
    if gh api "repos/$repo/git/ref/heads/$branch" >/dev/null 2>&1; then
        gh api -X PATCH "repos/$repo/git/refs/heads/$branch" \
            -f sha="$base" -F force=true >/dev/null
    else
        gh api -X POST "repos/$repo/git/refs" \
            -f ref="refs/heads/$branch" -f sha="$base" >/dev/null
    fi

    local f additions='[]'
    for f in "$@"; do
        additions=$(jq --arg path "$f" --arg contents "$(base64 -w0 "$f")" \
            '. + [{path: $path, contents: $contents}]' <<<"$additions")
    done

    jq -n --arg repo "$repo" --arg branch "$branch" --arg head "$base" \
        --arg title "$title" --argjson additions "$additions" '{
        query: "mutation($input: CreateCommitOnBranchInput!) { createCommitOnBranch(input: $input) { commit { oid } } }",
        variables: { input: {
            branch: { repositoryNameWithOwner: $repo, branchName: $branch },
            message: { headline: $title },
            expectedHeadOid: $head,
            fileChanges: { additions: $additions }
        } }
    }' | gh api graphql --input - --jq '.data.createCommitOnBranch.commit.oid'

    if [[ -n $pr ]]; then
        gh pr edit "$pr" --title "$title" --body-file "$body"
        echo "Updated pull request #$pr."
    else
        gh pr create --base main --head "$branch" --title "$title" --body-file "$body"
    fi
}
