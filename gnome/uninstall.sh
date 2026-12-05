#!/usr/bin/env bash
# Desinstala la extensión "Tapa despierta" de GNOME.
set -euo pipefail
UUID=tapa-despierta@agusgit-86.github.io
gnome-extensions disable "$UUID" 2>/dev/null || true
rm -rf "$HOME/.local/share/gnome-shell/extensions/$UUID"
echo "Desinstalada. Cerrá sesión y volvé a entrar para que desaparezca del todo."
