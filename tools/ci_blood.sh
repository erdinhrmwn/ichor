#!/bin/sh
# Puts the pinned Blood on a machine of GitHub Actions, after comparing it with a digest that is kept here.
set -eu

version=0.0.26
case "$(uname -s) $(uname -m)" in
  "Darwin arm64")
    system=macos-arm64
    digest=d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028
    ;;
  "Linux x86_64")
    system=linux-x86_64
    digest=48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6
    ;;
  "Linux aarch64")
    system=linux-arm64
    digest=5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870
    ;;
  MINGW*" x86_64")
    system=windows-x86_64
    digest=99ce754484151e748bb0a02d67c5e2889c25ba56f1b1a805a28bc4d96d3f3cbb
    ;;
  *)
    echo "ci_blood: no Blood for this system" >&2
    exit 1
    ;;
esac

for pin in workspace.blood exam/workspace.blood site/workspace.blood tools/workspace.blood; do
  grep -q "toolchain: \"$version\"" "$pin" || { echo "ci_blood: $pin wants another version" >&2; exit 1; }
done

kind=tar.gz
if [ "$system" = windows-x86_64 ]; then kind=zip; fi
archive=$RUNNER_TEMP/blood.$kind
curl -fsSL --retry 3 -o "$archive" \
  "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-$system.$kind"
if command -v sha256sum >/dev/null 2>&1; then check=sha256sum; else check='shasum -a 256'; fi
echo "$digest  $archive" | $check -c -

mkdir "$RUNNER_TEMP/blood"
if [ "$kind" = zip ]; then
  # The tar of Windows itself opens zip files, and Git for Windows has no program for them.
  "$SYSTEMROOT/System32/tar.exe" -xf "$(cygpath -w "$archive")" -C "$(cygpath -w "$RUNNER_TEMP/blood")"
  cygpath -w "$(dirname "$(find "$RUNNER_TEMP/blood" -name blood.exe | head -1)")" >> "$GITHUB_PATH"
else
  tar -xzf "$archive" -C "$RUNNER_TEMP/blood"
  echo "$RUNNER_TEMP/blood" >> "$GITHUB_PATH"
fi
