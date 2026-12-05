#!/usr/bin/env bash
# Junta la información para reportar cómo anduvo la prueba. No cambia nada.
UUID=tapa-despierta@agusgit-86.github.io
echo "== Sistema";      grep PRETTY_NAME /etc/os-release; gnome-shell --version; echo "Sesión: $XDG_SESSION_TYPE"
echo "== Extensión";    gnome-extensions info "$UUID" 2>&1 | grep -E "Estado|State|Enabled|Habilitad"
echo "== Bloqueos de suspensión activos (con el modo activo tiene que aparecer 'Tapa despierta')"
systemd-inhibit --list --no-pager 2>&1 | grep -iE "tapa|WHO" || echo "(ninguno de Tapa despierta)"
echo "== Errores de la extensión (último día)"
journalctl --user --since "-1 day" --no-pager -o cat 2>/dev/null | grep -i "tapa despierta" | tail -20 || true
journalctl --since "-1 day" --no-pager -o cat /usr/bin/gnome-shell 2>/dev/null | grep -i "tapa" | tail -20 || true
echo "== Últimas suspensiones"
journalctl --since "-1 day" --no-pager -o short -g "Lid closed|Suspending system|PM: suspend entry" 2>/dev/null | tail -10
