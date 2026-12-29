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
  MINGW*" x86_64") system=windows-x86_64 ;;
  *) stop "there is no release for this system" ;;
esac
wanted=${1:-$system}
set --
if [ "$wanted" != "$system" ]; then
  [ "$wanted" = linux-x86_64 ] || stop "only linux-x86_64 can be built on another system"
  set -- --target x86_64-unknown-linux-gnu
fi
program=ichor
name=ichor-$wanted.tar.gz
if [ "$wanted" = windows-x86_64 ]; then
  program=ichor.exe
  name=ichor-$wanted.zip
fi
version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
[ -n "$version" ] || stop "package.blood names no version"

blood check
blood lint
blood test
# For every processor of its kind, and not only for ones as new as this one.
BLOOD_CPU=generic blood build --release "$@" ichor.main -o "$program"
grep -q "VERSION: str = \"$version\"" src/main.blood || stop "main.blood and package.blood name different versions"
if [ "$wanted" = "$system" ]; then "./$program" --version; fi
if grep -aqF "$HOME" "$program"; then stop "the program holds a path of this computer"; fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/licenses" dist
cp "$program" LICENSE "$work/"
# Parts of Blood and its library are in the program, so their terms go with it.
found=$(command -v blood)
while [ -L "$found" ]; do
  target=$(readlink "$found")
  case $target in
    /*) found=$target ;;
    *) found=$(dirname "$found")/$target ;;
  esac
done
terms=$(dirname "$found")
# On Windows the program lies in a folder below them.
if [ "$wanted" = windows-x86_64 ]; then terms=$terms/..; fi
for file in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do
  cp "$terms/$file" "$work/licenses/blood-$file" || stop "there is no $file in $terms"
done

# Without the name of who packed it. The two systems have different programs for this.
if [ "$wanted" = windows-x86_64 ]; then
  (cd "$work" && "$SYSTEMROOT/System32/tar.exe" -a -cf files.zip "$program" LICENSE licenses)
  mv "$work/files.zip" "dist/$name"
elif [ "$(uname -s)" = Darwin ]; then
  COPYFILE_DISABLE=1 tar --uid 0 --gid 0 --uname root --gname wheel \
    -czf "dist/$name" -C "$work" ichor LICENSE licenses
else
  tar --owner=0 --group=0 --numeric-owner -czf "dist/$name" -C "$work" ichor LICENSE licenses
fi
if command -v sha256sum >/dev/null 2>&1; then check=sha256sum; else check='shasum -a 256'; fi
(cd dist && $check ichor-*.* > SHA256SUMS)
printf 'Version %s is ready:\n' "$version"
ls -l "dist/$name" dist/SHA256SUMS
