#!/usr/bin/env bash
# Shared local and CI checks. Run from any directory.
set -euo pipefail
cd "$(dirname "$0")/.."

case "$#:${1-}" in
  0:|1:--quick|1:--integration) ;;
  *) echo "Usage: scripts/check.sh [--quick | --integration]" >&2; exit 2 ;;
esac

shellcheck -S warning install.sh install.conf ai/build.sh scripts/*.sh \
  shell/bashrc clipboard/xclip ai/skills/*/*.sh tests/*.sh
export PYTHONDONTWRITEBYTECODE=1
python3 - <<'PY'
from pathlib import Path
for folder in ("ai", "clipboard", "scripts", "tests"):
    for path in Path(folder).rglob("*.py"):
        compile(path.read_bytes(), str(path), "exec")
PY

if [[ ${1-} == --quick ]]; then
  cd tests
  python3 -m unittest test_instructions.Instructions.test_skill_metadata \
    test_instructions.Renders.test_host_renders test_instructions.Renders.test_agent_blocks \
    test_instructions.Renders.test_bad_tags
  exit 0
fi

bash tests/snapshot.sh
python3 -m unittest discover -s tests
if [[ ${1-} == --integration ]]; then
  bash tests/install.sh
fi
