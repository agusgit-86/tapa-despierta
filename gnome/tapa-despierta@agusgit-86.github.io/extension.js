// Tapa despierta para GNOME Shell 45+.
// Activo: cerrar la tapa NO suspende. Se bloquea la sesión (GNOME apaga la
// pantalla al bloquear) y la computadora sigue funcionando.
//
// Cómo:
//  - logind: inhibidor "handle-lid-switch" en modo block -> logind no suspende al cerrar la tapa.
//  - gnome-session: inhibidor de suspensión -> no se suspende sola por inactividad.
//  - UPower: cuando la tapa se cierra, bloqueamos la pantalla.
// Todo se suelta al desactivar el modo, al deshabilitar la extensión o al cerrar sesión.

import GObject from 'gi://GObject';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';

import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import {QuickToggle, SystemIndicator} from 'resource:///org/gnome/shell/ui/quickSettings.js';

const GSM_INHIBIT_SUSPEND = 4;

const Indicator = GObject.registerClass(
class Indicator extends SystemIndicator {
    _init(ext) {
        super._init();
        this._ext = ext;
        this._lidFd = -1;
        this._sessionCookie = 0;
        this._lidSub = 0;
        this._gen = 0; // invalida respuestas D-Bus que llegan después de desactivar

        const iconOn = Gio.FileIcon.new(ext.dir.get_child('icons').get_child('tapa-activo.svg'));
        const iconOff = Gio.FileIcon.new(ext.dir.get_child('icons').get_child('tapa-apagado.svg'));

        // Ícono en la barra superior: solo se ve con el modo activo.
        this._indicator = this._addIndicator();
        this._indicator.gicon = iconOn;
        this._indicator.visible = false;

        this._toggle = new QuickToggle({
            title: 'Tapa despierta',
            subtitle: 'No suspender',
            gicon: iconOff,
            toggleMode: true,
        });
        this._toggle.connect('notify::checked', () => {
            const on = this._toggle.checked;
            this._toggle.gicon = on ? iconOn : iconOff;
            this._indicator.visible = on;
            if (on)
                this._activate();
            else
                this._deactivate();
        });
        this.quickSettingsItems.push(this._toggle);
    }

    _activate() {
        const gen = ++this._gen;

        Gio.DBus.system.call_with_unix_fd_list(
            'org.freedesktop.login1', '/org/freedesktop/login1',
            'org.freedesktop.login1.Manager', 'Inhibit',
            new GLib.Variant('(ssss)', ['handle-lid-switch', 'Tapa despierta',
                'Cerrar la tapa bloquea la pantalla en vez de suspender', 'block']),
            new GLib.VariantType('(h)'), Gio.DBusCallFlags.NONE, -1, null, null,
            (conn, res) => {
                try {
                    const [, fdList] = conn.call_with_unix_fd_list_finish(res);
                    const fd = fdList.steal_fds()[0];
                    if (gen !== this._gen)
                        GLib.close(fd);
                    else
                        this._lidFd = fd;
                } catch (e) {
                    this._fail('no se pudo bloquear la suspensión por tapa', e);
                }
            });

        Gio.DBus.session.call(
            'org.gnome.SessionManager', '/org/gnome/SessionManager',
            'org.gnome.SessionManager', 'Inhibit',
            new GLib.Variant('(susu)', ['tapa-despierta', 0, 'Tapa despierta activo', GSM_INHIBIT_SUSPEND]),
            new GLib.VariantType('(u)'), Gio.DBusCallFlags.NONE, -1, null,
            (conn, res) => {
                try {
                    const [cookie] = conn.call_finish(res).deepUnpack();
                    if (gen !== this._gen)
                        this._uninhibitSession(cookie);
                    else
                        this._sessionCookie = cookie;
                } catch (e) {
                    this._fail('no se pudo bloquear la suspensión por inactividad', e);
                }
            });

        this._lidSub = Gio.DBus.system.signal_subscribe(
            'org.freedesktop.UPower', 'org.freedesktop.DBus.Properties', 'PropertiesChanged',
            '/org/freedesktop/UPower', 'org.freedesktop.UPower', Gio.DBusSignalFlags.NONE,
            (_conn, _sender, _path, _iface, _signal, params) => {
                const [, changed] = params.recursiveUnpack();
                if (changed.LidIsClosed === true)
                    Main.screenShield?.lock(true);
            });
    }

    _deactivate() {
        this._gen++;
        if (this._lidSub) {
            Gio.DBus.system.signal_unsubscribe(this._lidSub);
            this._lidSub = 0;
        }
        if (this._lidFd >= 0) {
            try {
                GLib.close(this._lidFd);
            } catch (e) {
                logError(e, 'Tapa despierta');
            }
            this._lidFd = -1;
        }
        if (this._sessionCookie) {
            this._uninhibitSession(this._sessionCookie);
            this._sessionCookie = 0;
        }
    }

    _uninhibitSession(cookie) {
        Gio.DBus.session.call(
            'org.gnome.SessionManager', '/org/gnome/SessionManager',
            'org.gnome.SessionManager', 'Uninhibit', new GLib.Variant('(u)', [cookie]),
            null, Gio.DBusCallFlags.NONE, -1, null, null);
    }

    _fail(what, e) {
        logError(e, `Tapa despierta: ${what}`);
        Main.notify('Tapa despierta', `Error: ${what}. El modo se desactivó.`);
        this._toggle.checked = false;
    }

    destroy() {
        this._deactivate();
        this.quickSettingsItems.forEach(item => item.destroy());
        super.destroy();
    }
});

export default class TapaDespiertaExtension extends Extension {
    enable() {
        this._indicator = new Indicator(this);
        Main.panel.statusArea.quickSettings.addExternalIndicator(this._indicator);
    }

    // También corre en la pantalla de bloqueo ("session-modes" en metadata.json):
    // si GNOME deshabilitara la extensión al bloquear, se soltaría el inhibidor
    // y la notebook se suspendería con la tapa cerrada.
    disable() {
        this._indicator?.destroy();
        this._indicator = null;
    }
}
