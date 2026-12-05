# Tapa despierta

Cerrá la tapa de la notebook **sin que se suspenda**. La sesión se bloquea y la pantalla se apaga, pero la computadora sigue funcionando. Sirve para dejar trabajando un proceso largo (una descarga, una compilación, un agente de IA como Claude Code) con la tapa cerrada.

Se prende y se apaga con un botón al lado del reloj. Al abrir la tapa, pide la contraseña como siempre.

> Hecho con [Claude Code](https://claude.com/claude-code) 2.1.330 (Claude Opus 5.5).

## Elegí tu escritorio

| Escritorio | Estado | Instrucciones |
|---|---|---|
| **KDE Plasma 6** | ✅ Probado (Fedora 44, Plasma 6.8) | [`plasma/`](plasma/README.md) |
| **GNOME 45 o más nuevo** | 🧪 Experimental, todavía sin probar | [`gnome/`](gnome/README.md) |

No funciona en Plasma 5, XFCE ni otros escritorios.

Si no sabés cuál usás, corré esto en una terminal:

```bash
echo $XDG_CURRENT_DESKTOP
```

## Qué hace

| | Modo apagado (normal) | Modo activo |
|---|---|---|
| Al cerrar la tapa | Se suspende | Bloquea la sesión y apaga la pantalla |
| Suspensión por inactividad | La de tu configuración | Desactivada |
| Batería crítica | Lo de tu configuración | Igual (se protege) |

| Activo | Apagado |
|:---:|:---:|
| ![Ícono con el modo activo: candado con raya roja](docs/icono-activo.png) | ![Ícono con el modo apagado: candado con "zz"](docs/icono-apagado.png) |
| A la vista al lado del reloj | Escondido hasta que lo actives |

Los íconos son del tema Breeze de KDE (LGPL) y se ven como en el tema oscuro.

## ⚠️ Ojo

Con el modo activo la notebook **no se suspende**, aunque la tapa esté cerrada. Sigue gastando batería y puede calentarse si la guardás en una mochila. Desactivalo antes de guardarla.

## Estructura del repositorio

```
tapa-despierta/
├── plasma/   versión para KDE Plasma 6 (script, botón de la bandeja, instalador)
├── gnome/    versión para GNOME 45+ (extensión, instalador, diagnóstico)
├── docs/     imágenes del README
└── LICENSE
```

## Créditos

Versión 1.0. Hecho con [Claude Code](https://claude.com/claude-code) 2.1.330 (modelo Claude Opus 5.5), el asistente de programación de Anthropic.

## Licencia

MIT
