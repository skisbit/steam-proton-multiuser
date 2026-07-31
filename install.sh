#!/usr/bin/env bash
set -Eeuo pipefail

PREFIX="$HOME/.local/bin"
TARGET="$PREFIX/steam-multiuser"

mkdir -p "$PREFIX"

install -m 755 steam-proton-multiuser "$TARGET"

printf 'Installed successfully: %s\n' "$TARGET"

printf 'Run Steam in multi-user mode with:\n'
printf '  steam-proton-multiuser\n\n'

printf 'Notes:\n'
printf ' - Do not run steam-multiuser with sudo.\n'
printf ' - The script uses Linux user namespaces; your system must allow them.\n'
printf ' - Install separately for each user who wants to use it.\n'

case ":$PATH:" in
    *":$PREFIX:"*)
        ;;
    *)
        printf '\nAdd this to your shell profile:\n'
        printf 'export PATH="$HOME/.local/bin:$PATH"\n'
        ;;
esac
