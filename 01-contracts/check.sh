#!/usr/bin/env bash
set -euo pipefail
demo=$(cd "$(dirname "$0")" && pwd)
root=$(cd "${1:?Pass the path to the Anthropic checkout}" && pwd)
test "$(git -C "$root" rev-parse HEAD)" = 3237c1496bb7566637d2bacf51c67d8c984d4e56 || { echo 'Unexpected upstream revision' >&2; exit 2; }
cd "$root/rattle"
test -x build/rattle || { echo 'Build Rattle first' >&2; exit 2; }
for name in b2hn_good b2hn_bad; do
  if [[ -e "examples/$name" || -L "examples/$name" ]]; then
    diff -r "$demo/examples/$name" "examples/$name" || exit 2
  else
    cp -R "$demo/examples/$name" examples/
  fi
done
log=$(mktemp)
trap 'rm -f "$log"' EXIT
bazel --batch build --jobs=5 --color=no --curses=no //examples/b2hn_good
rc=0
bazel --batch build --jobs=5 --color=no --curses=no //examples/b2hn_bad >"$log" 2>&1 || rc=$?
cat "$log"
test "$rc" = 1
grep -Fq 'goal returns, line 6' "$log"
grep -Fq 'at `known.args.x` = `254`' "$log"
echo 'Both outcomes matched. The strict bound fails at x = 254.'
