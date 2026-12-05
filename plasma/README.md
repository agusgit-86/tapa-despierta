# Tapa despierta para KDE Plasma 6

Un botón para la bandeja del sistema, al lado del reloj. Cuando está activo, cerrar la tapa de la notebook **no la suspende**: la sesión se bloquea y la pantalla se apaga a los 10 segundos, pero la computadora sigue funcionando.

✅ **Probado** en Fedora 44 KDE Plasma Desktop (Plasma 6.8, Wayland).

## Requisitos

- **KDE Plasma 6** con PowerDevil, la gestión de energía de KDE que viene con Plasma.
- systemd, para `busctl`.
- Las herramientas `kreadconfig6`, `kwriteconfig6` y `kpackagetool6`, que vienen con Plasma 6.

Debería funcionar en cualquier distribución con Plasma 6 (Kubuntu, KDE neon, openSUSE, Arch, etc.), en Wayland o X11. **No funciona** en Plasma 5.

## Instalar

No necesita `sudo`. Se instala solo para tu usuario.

```bash
git clone https://github.com/agusgit-86/tapa-despierta.git
cd tapa-despierta/plasma
./install.sh
```

El instalador reinicia el panel de Plasma. Es normal que parpadee unos segundos. Después vas a encontrar **Tapa despierta** en la flechita (^) al lado del reloj. Tocás el ícono y usás el interruptor.

## Usarlo desde la terminal

```bash
tapa-despierta on       # activar
tapa-despierta off      # desactivar
tapa-despierta toggle   # cambiar de estado
tapa-despierta status   # muestra "on" u "off"
```

## Desinstalar

```bash
./uninstall.sh
```

Desactiva el modo, saca el ícono de la bandeja y borra los archivos. La configuración de energía queda como estaba antes de instalarlo.

## Cómo funciona

Al activarlo, `tapa-despierta` escribe tres valores en `~/.config/powerdevilrc` para los perfiles de corriente, batería y batería baja:

- `LidAction=32`: al cerrar la tapa, bloquear la pantalla en vez de suspender.
- `AutoSuspendAction=0`: no suspender por inactividad.
- `TurnOffDisplayIdleTimeoutWhenLockedSec=10`: apagar la pantalla 10 segundos después de bloquearse.

Después le pide a PowerDevil que relea su configuración por D-Bus (`reparseConfiguration` y `refreshStatus`). Al desactivarlo borra esas mismas claves, así que vuelven tus valores de siempre.

El ícono es un plasmoide en QML (`plasmoid/org.agus.tapadespierta`) que llama al script.

## Archivos

| Archivo | Qué es |
|---|---|
| `tapa-despierta` | Script que activa y desactiva el modo |
| `plasmoid/org.agus.tapadespierta/` | El botón de la bandeja del sistema |
| `install.sh` / `uninstall.sh` | Instalar y desinstalar |
