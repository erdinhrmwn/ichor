#!/bin/sh
# Checks Ichor, builds it, and packs what a release offers for download into dist/. It publishes nothing.
#
#   tools/release.sh               for this system
#   tools/release.sh linux-x86_64  for Intel and AMD, on Linux with their C library for cross-compiling
set -eu

stop() { printf 'release: %s\n' "$*" >&2; exit 1; }

cd -- "$(dirname -- "$0")/.."
case "$(uname -s) $(uname -m)" in
  "Darwin arm64") system=macos-arm64 ;;
  "Linux x86_64") system=linux-x86_64 ;;
  "Linux aarch64") system=linux-arm64 ;;
  *) stop "there is no release for this system" ;;
esac
wanted=${1:-$system}
set --
if [ "$wanted" != "$system" ]; then
  [ "$wanted" = linux-x86_64 ] || stop "only linux-x86_64 can be built on another system"
  set -- --target x86_64-unknown-linux-gnu
fi
name=ichor-$wanted.tar.gz
version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
[ -n "$version" ] || stop "package.blood names no version"

blood check
blood lint
blood test
# For every processor of its kind, and not only for ones as new as this one.
BLOOD_CPU=generic blood build --release "$@" ichor.main -o ichor
grep -q "VERSION: str = \"$version\"" src/main.blood || stop "main.blood and package.blood name different versions"
if [ "$wanted" = "$system" ]; then ./ichor --version; fi
if grep -aqF "$HOME" ichor; then stop "the program holds a path of this computer"; fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/licenses" dist
cp ichor LICENSE "$work/"
# Parts of Blood and its library are in the program, so their terms go with it.
found=$(command -v blood)
while [ -L "$found" ]; do
  target=$(readlink "$found")
  case $target in
    /*) found=$target ;;
    *) found=$(dirname "$found")/$target ;;
  esac
done
for file in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do
  cp "$(dirname "$found")/$file" "$work/licenses/blood-$file" || stop "there is no $file beside $found"
done

# Without the name of who packed it. The two systems have different programs for this.
if [ "$(uname -s)" = Darwin ]; then
  COPYFILE_DISABLE=1 tar --uid 0 --gid 0 --uname root --gname wheel \
    -czf "dist/$name" -C "$work" ichor LICENSE licenses
else
  tar --owner=0 --group=0 --numeric-owner -czf "dist/$name" -C "$work" ichor LICENSE licenses
fi
if command -v sha256sum >/dev/null 2>&1; then check=sha256sum; else check='shasum -a 256'; fi
(cd dist && $check ichor-*.tar.gz > SHA256SUMS)
printf 'Version %s is ready:\n' "$version"
ls -l "dist/$name" dist/SHA256SUMS
