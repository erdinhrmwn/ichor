#!/bin/sh
# Checks Ichor, builds it, and packs what a release offers for download into dist/.
# It publishes nothing. install.sh takes the files from there.
set -eu

stop() { printf 'release: %s\n' "$*" >&2; exit 1; }

cd -- "$(dirname -- "$0")/.."
name=ichor-macos-arm64.tar.gz
version=$(sed -n 's/^    version: "\(.*\)"$/\1/p' package.blood)
pinned=$(sed -n 's/^    toolchain: "\(.*\)"$/\1/p' workspace.blood)
[ -n "$version" ] && [ -n "$pinned" ] || stop "package.blood or workspace.blood names no version"

blood check
blood lint
blood test
blood build --release ichor.main -o ichor
[ "$(./ichor --version)" = "ichor $version" ] || stop "main.blood and package.blood name different versions"
if strings -a ichor | grep -q "$HOME"; then stop "the program holds a path of this computer"; fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/licenses" dist
cp ichor LICENSE "$work/"
# Parts of Blood and its library are in the program, so their terms go with it.
blood_home=$HOME/.blood/toolchains/v$pinned
for file in LICENSE THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt; do
  cp "$blood_home/$file" "$work/licenses/blood-$file" || stop "$blood_home has no $file"
done

# Without the name of who packed it.
COPYFILE_DISABLE=1 tar --uid 0 --gid 0 --uname root --gname wheel -czf "dist/$name" -C "$work" ichor LICENSE licenses
(cd dist && shasum -a 256 "$name" > SHA256SUMS)
printf 'Version %s is ready:\n' "$version"
ls -l "dist/$name" dist/SHA256SUMS
