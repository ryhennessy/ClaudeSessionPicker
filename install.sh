#!/usr/bin/env bash
# Copy csess into ~/.local/bin (or $PREFIX/bin) and check dependencies.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
dest="${PREFIX:-$HOME/.local}/bin"

mkdir -p "$dest"
install -m 0755 "$here/csess" "$dest/csess"
echo "Installed csess to $dest/csess"

for dep in python3 fzf claude; do
  command -v "$dep" >/dev/null || echo "MISSING: $dep (required)"
done
command -v trash-put >/dev/null || echo "MISSING: trash-put (only needed for 'csess --delete'; package: trash-cli)"
case ":$PATH:" in *":$dest:"*) ;; *) echo "NOTE: $dest is not on your PATH" ;; esac

echo
echo "To get the Ctrl-G key binding, add this to ~/.zshrc (after the fzf lines):"
echo "  source $here/shell/csess.zsh"
