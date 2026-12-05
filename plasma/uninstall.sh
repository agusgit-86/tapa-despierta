#!/usr/bin/env bash
# Desinstala "Tapa despierta" y deja la configuración de energía como estaba.
set -euo pipefail

ID=org.agus.tapadespierta

[ -x "$HOME/.local/bin/tapa-despierta" ] && "$HOME/.local/bin/tapa-despierta" off >/dev/null

busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell evaluateScript s "
panels().forEach(function (p) {
  p.widgets('org.kde.plasma.systemtray').forEach(function (w) {
    w.currentConfigGroup = ['General'];
    ['extraItems', 'knownItems'].forEach(function (k) {
      var items = w.readConfig(k);
      if (typeof items === 'string') items = items.split(',');
      w.writeConfig(k, items.filter(function (i) { return i !== '$ID'; }));
    });
  });
});" >/dev/null

kpackagetool6 -t Plasma/Applet -r "$ID" 2>/dev/null || true
rm -f "$HOME/.local/bin/tapa-despierta"
systemctl --user restart plasma-plasmashell.service

echo "Desinstalado. Al cerrar la tapa, la notebook vuelve a suspenderse como siempre."
