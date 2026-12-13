#!/bin/sh
# snapshot.sh ROOT                  full output
# snapshot.sh ROOT save             HEAD, file and digest on separate lines
# snapshot.sh ROOT check FILE HASH  compare with the same baseline, even on retries
# Both differences and "unchanged" exit 0. Errors stop the review.
#
# This detects changes, not their author. It cannot see pushes, host actions,
# ignored files, nested repos, worktree/global/system config or outside changes.
set -eu

case ${2-} in
  save|'') [ "$#" -le 2 ] || { echo "Expected ROOT [save]" >&2; exit 2; } ;;
  check) [ "$#" -eq 4 ] || { echo "Expected check FILE HASH" >&2; exit 2; } ;;
  *) echo "Expected save or check" >&2; exit 2 ;;
esac

cd "${1:-.}"
top=$(git rev-parse --show-toplevel)
cd "$top"
cur=$(git branch --show-current)
snapshot_hash() { git hash-object --stdin; }

# Ignore other branches' tracking settings, which other worktrees can change.
# Check the config before status or diff can invoke a newly configured filter.
settings=$(git config --local --includes --list)
config=$(printf '%s\n' "$settings" | awk -v c="branch.$cur." '
  index($0, "branch.") != 1 || (c != "branch.." && index($0, c) == 1)' | snapshot_hash)
unset settings

snapshot() {
  echo "status:"
  git -c core.fsmonitor=false status --porcelain
  echo "head $(git rev-parse --verify -q HEAD || echo none)"
  echo "branch $cur"
  echo "refs:"
  git for-each-ref --format='  %(refname) %(objectname)' refs/heads refs/tags
  echo "stash:"
  git stash list --format='  %gd %H'
  echo "config $config"
  # Include assume-unchanged and skip-worktree flags, but not index timestamps.
  echo "index $(git ls-files --stage -v -z | snapshot_hash)"
  echo "diff $(git -c core.fsmonitor=false diff --no-ext-diff --no-textconv --binary | snapshot_hash)"
  # cksum continues past unreadable paths. Keep errors and paths inside the hash.
  echo "untracked $(git ls-files -o --exclude-standard -z | xargs -0 cksum -- 2>&1 | snapshot_hash)"
  echo "exclude $(cksum "$(git rev-parse --git-path info/exclude)" 2>&1 | snapshot_hash)"
  echo "hooks $(find "$(git rev-parse --git-path hooks)" -type f -exec cksum -- {} + 2>&1 | snapshot_hash)"
}

case ${2-} in
  '') snapshot; exit 0 ;;
  check)
    # Use the same bytes for validation and comparison. Keep final newlines.
    [ -f "$3" ] || { echo "Missing snapshot" >&2; exit 1; }
    before=$(cat < "$3" && printf .)
    before=${before%.}
    digest=$(printf '%s' "$before" | snapshot_hash)
    if [ "$digest" != "$4" ]; then
      echo "Saved snapshot changed" >&2
      exit 1
    fi
    if ! printf '%s' "$before" | grep -Fxq "config $config"; then
      echo "Git config changed. Stopped before status and diff." >&2
      exit 1
    fi ;;
esac

# Never put snapshot files in the tree being measured. Use full output only before
# launching children. A lost baseline cannot be reconstructed afterwards.
make_temp() {
  tempdir=$(cd "$1" 2>/dev/null && pwd -P) || return 1
  case "$tempdir" in "$top"|"$top"/*) return 1 ;; esac
  mktemp "$tempdir/agent-snapshot.XXXXXXXXXX" 2>/dev/null
}

if ! tmp=$(make_temp "${TMPDIR:-/tmp}"); then
  if [ "$2" = check ]; then
    # The shell may have changed since save. Reuse the baseline directory.
    tmp=$(make_temp "$(dirname "$3")") || {
      echo "Cannot create comparison file" >&2
      exit 1
    }
  else
    echo "No temporary file. Keep this full snapshot and compare manually with mode omitted."
    snapshot
    exit 0
  fi
fi

trap 'exit 1' HUP INT TERM
trap 'rm -f "$tmp"' EXIT
snapshot > "$tmp"
if [ "$2" = save ]; then
  digest=$(snapshot_hash < "$tmp")
  grep '^head ' "$tmp"
  printf '%s\n%s\n' "$tmp" "$digest"
  trap - EXIT
elif printf '%s' "$before" | diff - "$tmp"; then
  echo unchanged
else
  # diff exits 1 for differences, >1 for trouble.
  [ "$?" -eq 1 ] || exit 1
fi
