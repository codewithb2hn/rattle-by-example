#!/usr/bin/env bash
set -euo pipefail
demo=$(cd "$(dirname "$0")" && pwd)
root=$(cd "${1:?Supply the path to the Anthropic repository}" && pwd)
test "$(git -C "$root" rev-parse HEAD)" = 3237c1496bb7566637d2bacf51c67d8c984d4e56 || { echo 'Unexpected upstream revision' >&2; exit 2; }
cd "$root/rattle"
test -x build/rattle || { echo 'Bootstrap the compiler first' >&2; exit 2; }
targets=(good bad weak wrong exact narrow caller guard over seats)
for key in "${targets[@]}"; do
 name=b2hn_$key
 if [[ -e "examples/$name" || -L "examples/$name" ]]; then
   diff -r "$demo/$name" "examples/$name" || exit 2
 else
   cp -R "$demo/$name" examples/
 fi
done
log=$(mktemp)
trap 'rm -f "$log"' EXIT
for key in "${targets[@]}"; do
 rc=0
 bazel build --jobs=5 --color=no --curses=no --noshow_progress "//examples/b2hn_$key" >"$log" 2>&1 || rc=$?
 case "$key" in
    bad) claim='goal returns, line 6'; witness='at `known.args.x` = `254`' ;;
    wrong) claim='goal returns, line 6'; witness='at `known.args.x` = `0`' ;;
    caller) claim='goal next-requires, line 14'; witness='at `known.args.x` = `254`' ;;
    over) claim='goal returns-clause-unnamed-2, line 8'; witness='at `known.args.used` = `100`, `known.args.seats` = `1`' ;;
    *) test "$rc" = 0 && grep -Fq 'Build completed successfully' "$log" || { cat "$log"; exit 1; }
       echo "$key passed"; continue ;;
 esac
 test "$rc" = 1 && grep -Fq "$claim" "$log" && grep -Fq "$witness" "$log" || { cat "$log"; exit 1; }
 echo "$key failed as expected"
 grep -F "$claim" "$log"
 echo "$witness"
done
python3 "$demo/count.py"
