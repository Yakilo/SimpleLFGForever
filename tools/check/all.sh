#!/usr/bin/env bash
# Every check of the repository, the same ones CI runs (.github/workflows/ci.yml).
set -euo pipefail
cd "$(dirname "$0")/../.."

step() { printf '\n== %s\n' "$1"; }

step "Lua 5.1 syntax"
find . -name '*.lua' -not -path './.git/*' -not -path './dist/*' -print0 \
  | xargs -0 -n 100 luac5.1 -p
echo ok

step "luacheck"
luacheck . -q

step "Headless data & locale load (tools/check/load.lua)"
lua5.1 tools/check/load.lua

step "Line endings: LF only"
if grep -rlI $'\r' --exclude-dir=.git --exclude-dir=dist . ; then
  echo "the files above have CR line endings" >&2
  exit 1
fi
echo ok

step "Release contents: TOC, loaded files & assets (tools/release_curseforge.py)"
out="$(mktemp -d)"
trap 'rm -rf "$out"' EXIT
python3 tools/release_curseforge.py --dry-run --out-dir "$out"

printf '\nAll checks passed.\n'
