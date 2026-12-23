#!/usr/bin/env bash
# Exercise the Linux installer with temporary homes and no package managers.
set -euo pipefail
[[ $(uname) == Linux ]] || { echo "Installer integration requires Linux" >&2; exit 1; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
repo="$work/sample repo"
bin="$work/bin"
mkdir -p "$repo/ai" "$bin"
cp install.sh "$repo/"
cp -R shell git clipboard "$repo/"
cp ai/{agents.conf,build.sh,AGENTS.src.md} "$repo/ai/"
mkdir "$repo/ai/skills"
touch "$repo/ai/skills.txt"

# Only expose local utilities. Simulate already-installed optional tools.
for cmd in awk bash basename cat cmp cp cut dirname git grep hostname jq ln mkdir mv readlink rm sed tail tr uname; do
  ln -s "$(command -v "$cmd")" "$bin/$cmd"
done
for cmd in rg fd git-lfs tmux mise ast-grep yq; do
  ln -s /bin/false "$bin/$cmd"
done
printf '%s\n' '#!/bin/sh' 'echo enabled' > "$bin/gh"
chmod +x "$bin/gh"

run_install() {
  env -i HOME="$home" PATH="$bin" SHELL=/bin/bash "$repo/install.sh" > "$work/log" 2>&1 ||
    { cat "$work/log"; exit 1; }
  if grep -Ei 'warning|could not|failed|not found' "$work/log"; then exit 1; fi
}

for mode in default enabled override; do
  # Do not source a fork's machine settings or enable DNS changes in the test.
  : > "$repo/install.conf"
  if [[ $mode != default ]]; then
    echo 'CLAUDE_SAFEGUARDS=true' > "$repo/install.conf"
  fi
  home="$work/$mode"
  mkdir -p "$home/.claude"
  echo 'export KEEP=yes' > "$home/.bashrc"
  echo 'export LOCAL=yes' > "$home/.zshrc.local"
  ln -s "$repo/shell/zsh/zshrc" "$home/.zshrc"
  echo '[user]' > "$home/.gitconfig.local"
  echo 'email = test@example.invalid' >> "$home/.gitconfig.local"
  settings="$home/.claude/settings.json"
  if [[ $mode == enabled ]]; then
    echo '{"permissions":{"deny":["Read(.env)","Read(custom)"],"allow":["Bash(ls *)"]}}' > "$home/original"
    ln -s "$home/original" "$settings"
  elif [[ $mode == override ]]; then
    echo 'CLAUDE_SAFEGUARDS=false' > "$home/.ai-config.local"
  fi
  run_install
  grep -qx 'export KEEP=yes' "$home/.bashrc.bak"
  grep -qx 'export LOCAL=yes' "$home/.zshrc.local"
  grep -q '^alias claude=' "$home/.zshrc.local"
  cmp shell/zsh/zshrc "$repo/shell/zsh/zshrc"
  jq -e '.autoMemoryEnabled == false and .env.CLAUDE_CODE_SHELL != null' "$settings" >/dev/null
  if [[ $mode == enabled ]]; then
    [[ -L $settings ]]
    jq -e '.permissions.deny == ["Read(.env)", "Read(custom)"]' "$settings.ai-config.bak" >/dev/null
    jq -e '.permissions | .allow == ["Bash(ls *)"] and
      (.deny | .[:2] == ["Read(.env)", "Read(custom)"] and length == (unique | length)
      and (["Read(.env.local)", "Read(~/.ssh/id_*)", "Read(~/.config/gh/hosts.yml)",
                    "Bash(git reset *--hard*)", "Bash(git stash clear *)", "Bash(git clean -*f*)",
                    "Bash(git push --force *)"] - . == []))' "$settings" >/dev/null
  else
    jq -e '.permissions == null' "$settings" >/dev/null
  fi
  cp "$settings" "$work/before"
  cp "$home/.zshrc.local" "$work/zsh"
  run_install
  cmp "$settings" "$work/before"
  cmp "$home/.zshrc.local" "$work/zsh"
  echo "Installer passed twice ($mode)"
done
