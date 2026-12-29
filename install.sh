#!/bin/sh
# Installs Ichor, or updates it:
#
#   curl -fsSL https://raw.githubusercontent.com/erdinhrmwn/ichor/main/install.sh | sh
#
# ICHOR_BIN   the folder to install to, instead of ~/.local/bin
# ICHOR_FROM  the address to download from, instead of the latest release
set -eu

NAME=ichor-macos-arm64.tar.gz
RELEASE=https://github.com/erdinhrmwn/ichor/releases/latest/download

say() { printf '%s\n' "$*"; }
stop() { printf 'install: %s\n' "$*" >&2; exit 1; }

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
  [ "$(uname -s) $(uname -m)" = "Darwin arm64" ] || stop "Ichor needs a Mac with an Apple chip"
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 15 ] || stop "Ichor needs macOS 15 or later"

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
    fetch "$NAME" --progress-bar
  else
    fetch "$NAME" --silent --show-error
  fi
  (cd "$work" && grep "  $NAME\$" SHA256SUMS | shasum -a 256 -c - >/dev/null 2>&1) ||
    stop "the download is damaged, and nothing was installed"
  tar -xzf "$work/$NAME" -C "$work" ichor
  version=$("$work/ichor" --version) || stop "the program does not start, and nothing was installed"

  # Moved into place in one step, so that a running Ichor is not disturbed.
  mkdir -p -- "$bin"
  new=$(mktemp "$bin/.ichor.XXXXXX")
  cp -- "$work/ichor" "$new"
  chmod 755 "$new"
  mv -f -- "$new" "$target"
  say "Installed $version to $target"

  found=$(command -v ichor || true)
  case ":$PATH:" in
    *":$bin:"*)
      [ "$found" = "$target" ] || say "Your shell finds another one first: $found"
      ;;
    *)
      say ""
      say "Your shell does not look in $bin yet. Add this line to ~/.zshrc, and open a new terminal:"
      say "  export PATH=\"$bin:\$PATH\""
      ;;
  esac

  say ""
  say "Start it in the folder of a project: ichor"
  say "The first time, it asks for the address of your server and your key."
}

main
