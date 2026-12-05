#!/usr/bin/env bash
# Instala la extensión "Tapa despierta" para GNOME (no necesita sudo).
set -euo pipefail
cd "$(dirname "$0")"

UUID=tapa-despierta@agusgit-86.github.io
DEST="$HOME/.local/share/gnome-shell/extensions/$UUID"

command -v gnome-extensions >/dev/null || { echo "No encuentro 'gnome-extensions'. ¿Estás en GNOME?" >&2; exit 1; }
echo "Versión de GNOME: $(gnome-shell --version 2>/dev/null || echo desconocida)"

rm -rf "$DEST"
mkdir -p "$DEST"
cp -r "$UUID"/. "$DEST"/

if gnome-extensions enable "$UUID" 2>/dev/null; then
  echo "Listo. Abrí el menú de arriba a la derecha y buscá el botón 'Tapa despierta'."
else
  echo "Instalada. Ahora:"
  echo "  1. Cerrá sesión y volvé a entrar (GNOME necesita eso para ver extensiones nuevas)."
  echo "  2. Corré:  gnome-extensions enable $UUID"
fi
