# Tapa despierta para GNOME (experimental)

Extensión de GNOME Shell que agrega un botón **"Tapa despierta"** al menú de arriba a la derecha, donde están el Wi-Fi y el volumen. Cuando está activo, cerrar la tapa **no suspende** la notebook: la sesión se bloquea y la pantalla se apaga, pero la computadora sigue funcionando. Mientras esté activo, en la barra de arriba se ve un candado con una raya roja.

> ⚠️ **Todavía no fue probada en una notebook con GNOME.** La versión de KDE sí funciona. Si la probás, seguí las indicaciones de abajo y contale al autor cómo te fue.

## Requisitos

- GNOME 45 o más nuevo (Fedora 39+, Ubuntu 24.04+, Debian 13+, Arch, etc.).
- systemd (lo tienen casi todas las distribuciones).
- No necesita `sudo`.

Para saber tu versión de GNOME:

```bash
gnome-shell --version
```

---

## Indicaciones para probarla

### 1. Instalar (5 minutos)

1. Descargá el proyecto y entrá a la carpeta de GNOME:

   ```bash
   git clone https://github.com/agusgit-86/tapa-despierta.git
   cd tapa-despierta/gnome
   ```

2. Instalá:

   ```bash
   ./install.sh
   ```

3. **Cerrá sesión y volvé a entrar.** GNOME no ve las extensiones nuevas hasta que entrás de nuevo.
4. Activá la extensión:

   ```bash
   gnome-extensions enable tapa-despierta@agusgit-86.github.io
   ```

5. Abrí el menú de arriba a la derecha. Tiene que aparecer el botón **"Tapa despierta"**.

### 2. Probar que el botón funciona (1 minuto)

1. Tocá el botón **Tapa despierta** para activarlo.
2. ✅ Arriba, en la barra, tiene que aparecer un candado con una raya roja.
3. Corré esto en una terminal:

   ```bash
   systemd-inhibit --list | grep -i tapa
   ```

4. ✅ Tiene que aparecer una línea con `Tapa despierta` y `handle-lid-switch`.

### 3. Probar con la tapa (3 minutos)

Dejá algo andando para saber si la computadora siguió viva. Por ejemplo, abrí una terminal y corré:

```bash
while true; do date; sleep 5; done
```

1. Con el modo **activo**, cerrá la tapa.
2. Esperá **2 minutos**.
3. Abrí la tapa.
4. ✅ Tiene que pedir la contraseña, porque la sesión quedó bloqueada.
5. Entrá y mirá la terminal.
6. ✅ La hora tiene que haber seguido avanzando cada 5 segundos, sin un salto de 2 minutos. Si hay un salto, la notebook se suspendió.

### 4. Probar que al desactivarlo vuelve a lo normal (2 minutos)

1. Desactivá el botón **Tapa despierta**.
2. ✅ El candado de la barra de arriba tiene que desaparecer.
3. Cerrá la tapa, esperá 30 segundos y abrila.
4. ✅ La notebook tiene que haberse suspendido como siempre. En la terminal se nota un salto en la hora.

### 5. Mandar el resultado

Corré esto y mandale **todo lo que muestra** al autor, junto con qué pasos salieron bien (✅) y cuáles no:

```bash
./diagnostico.sh
```

No cambia nada en tu computadora: solo muestra la versión de GNOME, el estado de la extensión y los errores que haya.

### Si algo sale mal

- Desactivá el botón o deshabilitá la extensión:

  ```bash
  gnome-extensions disable tapa-despierta@agusgit-86.github.io
  ```

- Si GNOME se traba, cerrar sesión desactiva el modo solo.
- Para desinstalar:

  ```bash
  ./uninstall.sh
  ```

---

## Cómo funciona

- **logind:** pide un bloqueo `handle-lid-switch`, así el sistema no suspende al cerrar la tapa.
- **gnome-session:** pide un bloqueo de suspensión, así no se suspende sola por inactividad.
- **UPower:** cuando avisa que la tapa se cerró, la extensión bloquea la pantalla. GNOME apaga la pantalla al bloquearse.

Todo se suelta al desactivar el botón, al deshabilitar la extensión o al cerrar sesión. El modo arranca siempre **apagado** al entrar a la sesión.

## ⚠️ Ojo

Con el modo activo la notebook no se suspende, aunque la tapa esté cerrada. Sigue gastando batería y puede calentarse si la guardás en una mochila. Desactivalo antes de guardarla.
