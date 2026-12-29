#!/bin/sh
# Installs Ichor, or updates it:
#
#   curl -fsSL https://raw.githubusercontent.com/erdinhrmwn/ichor/main/install.sh | sh
#
# ICHOR_BIN   the folder to install to, instead of ~/.local/bin
# ICHOR_FROM  the address to download from, instead of the latest release
set -eu

RELEASE=https://github.com/erdinhrmwn/ichor/releases/latest/download

say() { printf '%s\n' "$*"; }
stop() { printf 'install: %s\n' "$*" >&2; exit 1; }

# The name of the download for this computer.
name_for_here() {
  case "$(uname -s) $(uname -m)" in
    "Darwin arm64")
      [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || stop "Ichor needs macOS 15 or later"
      say ichor-macos-arm64.tar.gz
      ;;
    "Linux x86_64") say ichor-linux-x86_64.tar.gz ;;
    "Linux aarch64" | "Linux arm64") say ichor-linux-arm64.tar.gz ;;
    *) stop "there is no Ichor for $(uname -s) on $(uname -m) yet" ;;
  esac
}

# Compares FILE in the current folder with its line in SHA256SUMS.
is_whole() {
  if command -v sha256sum >/dev/null 2>&1; then check=sha256sum; else check='shasum -a 256'; fi
  grep "  $1\$" SHA256SUMS | $check -c - >/dev/null 2>&1
}

# fetch FILE [CURL OPTION...]
fetch() {
  file=$1
  shift
  curl -fSL "$@" --proto "$protocols" --retry 2 --connect-timeout 15 -o "$work/$file" "$from/$file" ||
    stop "cannot download $from/$file"
}

# All of it is a function, so that a download that breaks off runs nothing.
main() {
  [ -n "${HOME:-}" ] || stop "HOME is not set"
  name=$(name_for_here)

  bin=${ICHOR_BIN:-$HOME/.local/bin}
  case $bin in
    /*) ;;
    *) stop "ICHOR_BIN has to be a full path" ;;
  esac
  target=$bin/ichor
  [ ! -d "$target" ] || stop "$target is a folder"

  from=${ICHOR_FROM:-$RELEASE}
  protocols='=https'
  if [ -n "${ICHOR_FROM:-}" ]; then protocols='=https,http,file'; fi

  work=$(mktemp -d)
  new=
  trap 'rm -rf -- "$work"; [ -z "$new" ] || rm -f -- "$new"' EXIT
  trap 'exit 130' INT TERM

  say "Downloading Ichor..."
  fetch SHA256SUMS --silent --show-error
  # The bar is for people. In a log it would only be noise.
  if [ -t 2 ]; then
    fetch "$name" --progress-bar
  else
    fetch "$name" --silent --show-error
  fi
  (cd "$work" && is_whole "$name") ||
    stop "the download is damaged, and nothing was installed"
  tar -xzf "$work/$name" -C "$work" ichor
  version=$("$work/ichor" --version) || stop "the program does not start, and nothing was installed"

  # Moved into place in one step, so that a running Ichor is not disturbed.
  mkdir -p -- "$bin"
  new=$(mktemp "$bin/.ichor.XXXXXX")
  cp -- "$work/ichor" "$new"
  chmod 755 "$new"
  mv -f -- "$new" "$target"
  say "Installed $version to $target"

  found=$(command -v ichor || true)
  case ${SHELL:-} in
    */zsh) profile='~/.zshrc' ;;
    */bash) profile='~/.bashrc' ;;
    *) profile='the profile of your shell' ;;
  esac
  case ":$PATH:" in
    *":$bin:"*)
      [ "$found" = "$target" ] || say "Your shell finds another one first: $found"
      ;;
    *)
      say ""
      say "Your shell does not look in $bin yet. Add this line to $profile, and open a new terminal:"
      say "  export PATH=\"$bin:\$PATH\""
      ;;
  esac

  say ""
  if [ "$(uname -s)" = Linux ] && ! command -v bwrap >/dev/null 2>&1; then
    say "Install the package bubblewrap too: without its sandbox Ichor runs no commands."
    say ""
  fi
  say "Start it in the folder of a project: ichor"
  say "The first time, it asks for the address of your server and your key."
}

main
