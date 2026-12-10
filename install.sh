#!/bin/bash
# install.sh - build contacts-organizer and install it, no tests.
#
# Usage: ./install.sh [--apply] [--dest DIR] [-h | --help | help]
# Without --apply it is a dry run: it prints what it would install and
# writes nothing.
#
# swift build -c release, then copies .build/release/contacts-organizer to
# DIR (default ~/.local/bin) and prints "installed: PATH". A copy, not a
# link, so it keeps working when built from a throwaway copy of the repo.
# macOS 13 or later. Tests run only by hand (swift test).
# install_all_my_apps_from_repos.sh calls this.
apply=0 args=()
for a in "$@"; do if [ "$a" = --apply ]; then apply=1; else args+=("$a"); fi; done
set -- ${args[@]+"${args[@]}"}
case "${1:-}" in -h|--help) sed -n '2s/^# \{0,1\}//p' "$0"; exit 0;; help) sed -n '2,/^[^#]/s/^# \{0,1\}//p' "$0"; exit 0;; esac
set -euo pipefail
cd "$(dirname "$0")"
dest="$HOME/.local/bin"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dest) dest="${2:?--dest needs a folder}"; shift 2 ;;
    *) echo "install.sh: unknown argument $1 (see ./install.sh --help)" >&2; exit 2 ;;
  esac
done
if [ "$apply" = 0 ]; then
  echo "dry run: would build contacts-organizer and install $dest/contacts-organizer"
  echo "nothing written; run ./install.sh --apply to install"
  exit 0
fi
swift build -c release
mkdir -p "$dest"
rm -f "$dest/contacts-organizer"
install -m 755 .build/release/contacts-organizer "$dest/contacts-organizer"
echo "installed: $dest/contacts-organizer"
