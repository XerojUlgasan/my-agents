#!/usr/bin/env bash
# Upload proof files to a repository's factory-evidence branch and print Markdown for a comment.
#   evidence.sh --init OWNER/REPO             create the branch, once per repository
#   evidence.sh OWNER/REPO ISSUE FILE...      upload files
set -euo pipefail

BRANCH=factory-evidence
MAX_BYTES=$((20 * 1024 * 1024))
die() { echo "evidence.sh: $*" >&2; exit 1; }

if [[ "${1:-}" == "--init" ]]; then
  repo=${2:?usage: evidence.sh --init OWNER/REPO}
  if gh api "repos/$repo/git/ref/heads/$BRANCH" >/dev/null 2>&1; then
    echo "$BRANCH already exists in $repo"; exit 0
  fi
  # A commit without parents keeps this branch separate from the code.
  tree=$(gh api "repos/$repo/git/trees" -f 'tree[][path]=README.md' -f 'tree[][mode]=100644' \
    -f 'tree[][type]=blob' -f 'tree[][content]=Screenshots from the software factory. Never merge this branch.' -q .sha)
  commit=$(gh api "repos/$repo/git/commits" -f message='Start evidence branch [skip ci]' -f tree="$tree" -q .sha)
  gh api "repos/$repo/git/refs" -f ref="refs/heads/$BRANCH" -f sha="$commit" >/dev/null
  echo "Created $BRANCH in $repo"; exit 0
fi

[[ $# -ge 3 ]] || die "usage: evidence.sh OWNER/REPO ISSUE FILE..."
repo=$1 issue=$2; shift 2
[[ $repo =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] || die "not OWNER/REPO: $repo"
[[ $issue =~ ^[0-9]+$ ]] || die "not an issue number: $issue"

# Check every file before uploading any.
for file in "$@"; do
  [[ -f $file ]] || die "no such file: $file"
  [[ ${file,,} =~ \.(png|jpg|jpeg|gif|webp|mp4|webm)$ ]] || die "not a picture or video: $file"
  (( $(stat -c %s "$file") <= MAX_BYTES )) || die "larger than 20 MB: $file"
done

stamp=$(date -u +%Y%m%dT%H%M%SZ)-$$
for file in "$@"; do
  name=$(basename "$file" | tr -c 'A-Za-z0-9._\n-' '-')
  path="issue-$issue/$stamp/$name"
  sha=
  for try in 1 2 3; do   # another agent uploading at the same moment causes a conflict
    if sha=$(base64 -w0 "$file" | python3 -c 'import json,sys
print(json.dumps({"message": sys.argv[1], "branch": sys.argv[2], "content": sys.stdin.read()}))' \
      "Evidence for #$issue [skip ci]" "$BRANCH" |
      gh api -X PUT "repos/$repo/contents/$path" --input - -q .commit.sha); then break; fi
    sha=; sleep "$try"
  done
  [[ -n $sha ]] || die "upload failed: $file (has --init been run for $repo?)"
  url="https://github.com/$repo/blob/$sha/$path"
  case "${name,,}" in
    *.mp4|*.webm) echo "[Video: ${name%.*}]($url)" ;;
    *) echo "![${name%.*}]($url?raw=true)" ;;
  esac
done
