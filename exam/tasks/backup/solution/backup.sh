#!/bin/sh
# Packs a folder into the next backup, and keeps only the last ones.
refuse() {
  echo "$1" >&2
  echo "usage: backup.sh SOURCE TARGET KEEP" >&2
  exit 2
}

[ $# -eq 3 ] || refuse "three arguments are needed"
[ -d "$1" ] || refuse "$1 is no folder"
case $3 in
  '' | *[!0-9]*) refuse "KEEP has to be a number" ;;
esac
[ "$3" -gt 0 ] || refuse "KEEP has to be above 0"

mkdir -p "$2" || exit 1
target=$(cd "$2" && pwd)

numbers() {
  for file in "$target"/backup-*.tar.gz; do
    number=${file##*/backup-}
    number=${number%.tar.gz}
    case $number in
      '' | *[!0-9]*) ;;
      *) echo "$number" ;;
    esac
  done | sort -n
}

last=$(numbers | tail -n 1)
source=$(cd "$1" && pwd)
tar -czf "$target/backup-$((${last:-0} + 1)).tar.gz" -C "$(dirname "$source")" "$(basename "$source")" || exit 1

count=$(numbers | wc -l)
numbers | head -n "$((count > $3 ? count - $3 : 0))" | while read -r number; do
  rm -- "$target/backup-$number.tar.gz"
done
