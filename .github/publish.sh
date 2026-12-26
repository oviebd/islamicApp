#!/usr/bin/env bash
# Saves a folder of results to its own branch, replacing the last one.
set -e
name="$1"; dir="$2"
tmp=$(mktemp -d); mkdir -p "$dir"; cp -R "$dir/." "$tmp/"
echo "$GITHUB_SHA" > "$tmp/commit.txt"
cd "$tmp"
git init -q -b "results/$name"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add -A && git commit -qm "Results of $name for ${GITHUB_SHA:0:7}"
git push -qf "https://x-access-token:$GITHUB_TOKEN@github.com/$GITHUB_REPOSITORY.git" "results/$name"
