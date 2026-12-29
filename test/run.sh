#!/usr/bin/env bash
# The tests at -O0 and -O2, then what each examples/*.xl prints, compared with test/<name>.out.
set -u
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

xl pkg install || exit 1
for opt in -O0 -O2; do
  echo "== xl test $opt"
  xl test "$opt" || fail=1
done
for src in examples/*.xl; do
  name=$(basename "$src" .xl)
  echo "== $src"
  xl build "$src" -o "$work/$name.exe" || { fail=1; continue; }
  "$work/$name.exe" </dev/null 2>&1 | tr -d '\r' | diff - <(tr -d '\r' <"test/$name.out") || fail=1
done
exit $fail
