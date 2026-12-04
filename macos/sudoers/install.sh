#!/usr/bin/env bash
# Installs the sudoers rules in this directory, for USER_NAME (default: whoever owns this
# checkout, so running it as an admin account still targets you). Run from an admin account:
#   bash ~you/dotfiles/macos/sudoers/install.sh            # or: USER_NAME=you bash .../install.sh
set -euo pipefail
dir=$(cd "$(dirname "$0")" && pwd)
user=${USER_NAME:-$(stat -f %Su "$dir")}
id "$user" >/dev/null 2>&1 || { echo "no such user: $user" >&2; exit 1; }
tmp=$(mktemp); trap 'rm -f "$tmp"' EXIT
for f in "$dir"/*; do
    case "$f" in *.sh) continue ;; esac
    sed "s/__USER__/$user/g" "$f" > "$tmp"
    sudo visudo -cf "$tmp"
    sudo install -m 0440 -o root -g wheel "$tmp" "/etc/sudoers.d/$(basename "$f")"
    echo "installed /etc/sudoers.d/$(basename "$f") for $user"
done
