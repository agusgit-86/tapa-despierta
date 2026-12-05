#!/usr/bin/env bash
# Instala "Tapa despierta" para el usuario actual (no necesita sudo).
set -euo pipefail
cd "$(dirname "$0")"

ID=org.agus.tapadespierta

for cmd in kreadconfig6 kwriteconfig6 busctl kpackagetool6; do
  command -v "$cmd" >/dev/null || { echo "Falta '$cmd'. ¿Estás en KDE Plasma 6?" >&2; exit 1; }
done

install -Dm755 tapa-despierta "$HOME/.local/bin/tapa-despierta"

if kpackagetool6 -t Plasma/Applet -s "$ID" >/dev/null 2>&1; then
  kpackagetool6 -t Plasma/Applet -u "plasmoid/$ID"
else
  kpackagetool6 -t Plasma/Applet -i "plasmoid/$ID"
fi

# Lo suma a la bandeja del sistema (al lado del reloj).
busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "
panels().forEach(function (p) {
  p.widgets('org.kde.plasma.systemtray').forEach(function (w) {
    w.currentConfigGroup = ['General'];
    ['extraItems', 'knownItems'].forEach(function (k) {
      var items = w.readConfig(k);
      if (typeof items === 'string') items = items.split(',');
      if (items.indexOf('$ID') < 0) { items.push('$ID'); w.writeConfig(k, items); }
    });
  });
});" >/dev/null

# Plasma necesita reiniciarse para mostrar el nuevo ícono.
systemctl --user restart plasma-plasmashell.service

echo "Listo. Buscá 'Tapa despierta' en la flechita (^) al lado del reloj."
