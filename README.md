# Tapa despierta

Un botón para la bandeja del sistema de **KDE Plasma 6**. Cuando está activo, cerrar la tapa de la notebook **no la suspende**: la sesión se bloquea y la pantalla se apaga, pero la computadora sigue funcionando. Sirve para dejar trabajando un proceso largo (una descarga, una compilación, un agente de IA como Claude Code) con la tapa cerrada.

Al abrir la tapa, Plasma pide la contraseña como siempre.

> Hecho con [Claude Code](https://claude.com/claude-code) 2.1.330 (Claude Opus 5.5).

> **¿Usás GNOME?** Hay una versión experimental, todavía sin probar, en [`gnome/`](gnome/README.md). Esta página explica la versión para KDE.

## Qué hace

| | Modo apagado (normal) | Modo activo |
|---|---|---|
| Al cerrar la tapa | Se suspende | Bloquea la sesión y apaga la pantalla a los 10 s |
| Suspensión por inactividad | La de tu configuración | Desactivada |
| Batería crítica | Lo de tu configuración | Igual (se protege) |
| Ícono | Candado con "zz", en la flechita (^) de la bandeja | Candado con raya roja, a la vista al lado del reloj |

Se prende y se apaga desde la bandeja del sistema: tocás el ícono y usás el interruptor.

| Activo | Apagado |
|:---:|:---:|
| ![Ícono con el modo activo: candado con raya roja](docs/icono-activo.png) | ![Ícono con el modo apagado: candado con "zz"](docs/icono-apagado.png) |
| A la vista al lado del reloj | En la flechita (^) de la bandeja |

Los íconos son del tema Breeze de KDE (LGPL) y se ven como en el tema oscuro.

## Requisitos

- **KDE Plasma 6** con PowerDevil, la gestión de energía de KDE que viene con Plasma.
- systemd, para `busctl`.
- Las herramientas `kreadconfig6`, `kwriteconfig6` y `kpackagetool6`, que vienen con Plasma 6.

Probado en **Fedora 44 KDE Plasma Desktop** (Plasma 6.8, Wayland). Debería funcionar en cualquier distribución con Plasma 6 (Kubuntu, KDE neon, openSUSE, Arch, etc.), en Wayland o X11.

**No funciona** en Plasma 5, XFCE ni otros escritorios. Para GNOME 45 o más nuevo está la [versión experimental](gnome/README.md).

## Instalar

No necesita `sudo`. Se instala solo para tu usuario.

```bash
git clone https://github.com/agusgit-86/tapa-despierta.git
cd tapa-despierta
./install.sh
```

El instalador reinicia el panel de Plasma. Es normal que parpadee unos segundos. Después vas a encontrar **Tapa despierta** en la flechita (^) al lado del reloj.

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

## ⚠️ Ojo

Con el modo activo la notebook **no se suspende**, aunque la tapa esté cerrada. Sigue gastando batería y puede calentarse si la guardás en una mochila. Desactivalo antes de guardarla.

## Créditos

Versión 1.0. Hecho con [Claude Code](https://claude.com/claude-code) 2.1.330 (modelo Claude Opus 5.5), el asistente de programación de Anthropic.

## Licencia

MIT
