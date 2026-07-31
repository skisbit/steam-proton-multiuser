#!/usr/bin/env bash
set -Eeuo pipefail

PREFIX="$HOME/.local/bin"
TARGET="$PREFIX/steam-proton-multiuser"
LOCAL_COMPATDATA="$HOME/.steam/steam/steamapps/compatdata"

mkdir -p "$PREFIX"
mkdir -p "$LOCAL_COMPATDATA"

install -m 755 steam-proton-multiuser "$TARGET"

printf 'Installed successfully: %s\n' "$TARGET"

printf 'Run Steam in multi-user mode with:\n'
printf '  steam-proton-multiuser\n\n'

printf 'Notes:\n'
printf ' - Do not run steam-multiuser with sudo.\n'
printf ' - The script uses Linux user namespaces; your system must allow them.\n'
printf ' - Install separately for each user who wants to use it.\n'
printf ' - If you add a library you need to restart steam as it maps directories on startup.\n'

case ":$PATH:" in
    *":$PREFIX:"*)
        ;;
    *)
        printf '\nAdd this to your shell profile to use steam-proton-multiuser as a launch command:\n'
        printf 'export PATH="$HOME/.local/bin:$PATH"\n'
        ;;
esac
