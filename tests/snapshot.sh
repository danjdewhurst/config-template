#!/usr/bin/env bash
# Exercise best-idea through its installed symlink on Linux and macOS.
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/.config" TMPDIR="$tmp/temp files"
mkdir "$tmp/skills" "$TMPDIR" "$tmp/nonrepo"
ln -s "$PWD/ai/skills/best-idea" "$tmp/skills/best-idea"
skill="$tmp/skills/best-idea"
script="$skill/snapshot.sh"
checkout="$tmp/sample repo"
git init -q "$checkout"
repo() { git -C "$checkout" "$@"; }
repo config user.name Test
repo config user.email test@example.invalid
tracked="$checkout/example"
echo base > "$tracked"
repo add example
repo commit -qm base
snapshot() { sh "$script" "$checkout"; }

save_snapshot() {
  local saved
  saved=$(sh "$script" "$checkout" save)
  [[ "${saved%%$'\n'*}" == "head $(repo rev-parse HEAD)" ]]
  baseline=$(sed -n '2p' <<< "$saved")
  digest=$(sed -n '3p' <<< "$saved")
  [[ "$baseline" == "$(cd "$TMPDIR" && pwd -P)"/agent-snapshot.* ]]
  [[ "$(<"$baseline")" == "$(snapshot)" && "$saved" != *refs/* ]]
}
check_snapshot() { sh "$script" "$checkout" check "$baseline" "$digest"; }
expect_failure() {
  local expected=$1 status=0
  shift
  "$@" > "$tmp/output" 2> "$tmp/error" || status=$?
  [[ $status -eq $expected && ! -s "$tmp/output" && -s "$tmp/error" ]]
}

save_snapshot
[[ "$(check_snapshot)" == unchanged ]]
# Reuse the baseline for successive judges, including a retry.
[[ "$(check_snapshot)" == unchanged ]]
[[ "$(TMPDIR="$checkout" sh "$script" "$checkout" save)" == *"$(snapshot)" ]]
repo branch other
changes=$(check_snapshot)
[[ "$changes" == *refs/heads/other* && "$changes" != *'head '* ]]
repo branch -D other >/dev/null
repo tag marker
[[ "$(check_snapshot)" == *refs/tags/marker* ]]
repo tag -d marker >/dev/null
echo draft > "$tracked"
repo stash push -qm draft
changes=$(check_snapshot)
[[ "$changes" == *'stash@{0}'* && "$changes" != *'head '* && "$changes" != *'diff '* ]]
repo stash drop -q
repo update-index --assume-unchanged example
[[ "$(check_snapshot)" == *'index '* ]]
repo update-index --no-assume-unchanged example
repo update-index --skip-worktree example
[[ "$(check_snapshot)" == *'index '* ]]
repo update-index --no-skip-worktree example
echo test > "$checkout/.git/hooks/new"
[[ "$(check_snapshot)" == *'hooks '* ]]
rm "$checkout/.git/hooks/new"
echo '*.log' >> "$checkout/.git/info/exclude"
[[ "$(check_snapshot)" == *'exclude '* ]]
repo config example.setting changed
expect_failure 1 check_snapshot
grep -q 'Git config changed' "$tmp/error"
repo config --unset example.setting
repo commit --allow-empty -qm second
changes=$(check_snapshot)
[[ "$changes" == *'head '* && "$changes" == *"$(repo symbolic-ref HEAD)"* ]]
rm "$baseline"

# A detached checkout has no current branch settings to protect. Another
# worktree can push its branch and set its upstream during a review.
repo checkout -q --detach
save_snapshot
repo branch new-work
repo config branch.new-work.remote origin
repo config branch.new-work.merge refs/heads/new-work
changes=$(check_snapshot)
[[ "$changes" == *refs/heads/new-work* && "$changes" != *'config '* ]]
rm "$baseline"

# Status, HEAD and working file stay the same when only the staged blob changes.
echo staged-one > "$tracked"
repo add example
echo unstaged > "$tracked"
echo untracked-one > "$checkout/new file"
save_snapshot
status_before=$(repo status --porcelain)
echo staged-two > "$tracked"
repo add example
echo unstaged > "$tracked"
changes=$(check_snapshot)
[[ "$changes" == *'index '* && "$changes" != *'staged-two'* && "$changes" != *'refs/'* ]]
echo another-edit > "$tracked"
[[ "$(check_snapshot)" == *'diff '* ]]
echo untracked-two > "$checkout/new file"
[[ "$(check_snapshot)" == *'untracked '* ]]
[[ "$status_before" == "$(repo status --porcelain)" && "$(snapshot)" != *staged-two* ]]

expect_failure 2 sh "$script" "$checkout" bogus
expect_failure 2 sh "$script" "$checkout" save extra
expect_failure 2 sh "$script" "$checkout" check "$baseline"
expect_failure 128 sh "$script" "$tmp/nonrepo" check "$baseline" "$digest"
expect_failure 128 sh "$script" "$tmp/nonrepo" save
# A read-only session can still use full output, but cannot replace a lost baseline.
manual=$(TMPDIR="$tmp/no-dir" sh "$script" "$checkout" save)
[[ "${manual#*$'\n'}" == "$(snapshot)" ]]
actual=$(check_snapshot)
[[ "$(TMPDIR="$tmp/no-dir" check_snapshot)" == "$actual" ]]
printf '\n' >> "$baseline"
expect_failure 1 check_snapshot
grep -Fxq 'Saved snapshot changed' "$tmp/error"
rm "$baseline"
expect_failure 1 check_snapshot
if compgen -G "$TMPDIR/agent-snapshot.*" >/dev/null; then exit 1; fi
