#!/usr/bin/env bash
# Builds and runs every test/*.test.xl, then compares what each examples/*.xl prints with test/<name>.out.
#   test/run.sh [xlc] [stdlib dir]        (defaults: $XLC, else `xlc` on PATH; $XLANG_STD)
set -u
root=$(cd "$(dirname "$0")/.." && pwd)
# Git Bash on Windows: xlc is a Windows program and needs `D:/a/...`, not `/d/a/...`.
command -v cygpath >/dev/null 2>&1 && root=$(cygpath -m "$root")
xlc=${1:-${XLC:-xlc}}
std=${2:-${XLANG_STD:?the stdlib directory: test/run.sh <xlc> <std> or XLANG_STD}}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
exe=; case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) exe=.exe ;; esac
pass=0; fail=0

# The packages of xlang.toml, from the cache `xl pkg install` fills; what it lacks is cloned there.
modules=()
while read -r name tag; do
  dir=$root/.xlang/cache/$name@$tag
  [ -d "$dir" ] || git -c advice.detachedHead=false clone -q --depth 1 --branch "$tag" "https://$name" "$dir" || exit 1
  modules+=(-M "$name=$dir")
done < <(tr -d '\r' <"$root/xlang.toml" | sed -n 's/^"\(github.com[^"]*\)" *= *"\([^"]*\)"$/\1 \2/p')
build() { "$xlc" "$1" -M "std=$std" --import std "${modules[@]}" -DfeatureDefaultAllocator=true -o "$2"; }

for src in "$root"/test/*.test.xl "$root"/examples/*.xl; do
  name=$(basename "$src" .xl)
  if ! build "$src" "$work/$name$exe" 2>"$work/$name.err"; then
    echo "FAIL [$name] build"; cat "$work/$name.err"; fail=$((fail + 1)); continue
  fi
  out=$("$work/$name$exe" 2>&1); code=$?
  want=$root/test/$name.out
  if [ "$code" = 0 ] && { [ ! -f "$want" ] || [ "$out" = "$(tr -d '\r' <"$want")" ]; }; then
    echo "ok   [$name]"; pass=$((pass + 1))
  else
    echo "FAIL [$name] exit $code"; echo "$out"; fail=$((fail + 1))
  fi
done

echo "$pass passed, $fail failed"
[ "$fail" = 0 ]
