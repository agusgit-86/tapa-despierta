import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    property bool active: false
    readonly property string script: "$HOME/.local/bin/tapa-despierta"

    // Activo: el ícono queda a la vista al lado del reloj. Inactivo: va al menú de la flechita.
    Plasmoid.status: active ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus
    Plasmoid.icon: active ? "system-suspend-inhibited" : "system-suspend-uninhibited"
    toolTipMainText: "Tapa despierta"
    toolTipSubText: active
        ? "Activo: al cerrar la tapa se bloquea y apaga la pantalla, sin suspender"
        : "Inactivo: al cerrar la tapa la notebook se suspende"

    function run(arg) { executable.connectSource(script + " " + arg) }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []
        onNewData: function (source, data) {
            const lines = (data["stdout"] || "").trim().split("\n")
            root.active = lines[lines.length - 1] === "on"
            disconnectSource(source)
        }
    }

    Component.onCompleted: run("status")
    onExpandedChanged: if (expanded) run("status")

    // Por si se cambia desde la terminal.
    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.run("status") }

    fullRepresentation: PlasmaExtras.Representation {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: content.implicitHeight + Kirigami.Units.largeSpacing * 2

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                Layout.fillWidth: true
                Kirigami.Icon {
                    source: Plasmoid.icon
                    Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                    Layout.preferredHeight: Kirigami.Units.iconSizes.medium
                }
                PlasmaExtras.Heading {
                    level: 3
                    text: "No suspender al cerrar la tapa"
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }
                PlasmaComponents3.Switch {
                    checked: root.active
                    onToggled: root.run(checked ? "on" : "off")
                }
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                opacity: 0.8
                text: root.active
                    ? "Al cerrar la tapa se bloquea la sesión y la pantalla se apaga a los 10 segundos. La notebook sigue funcionando (Claude Code sigue trabajando). Tampoco se suspende sola por inactividad."
                    : "Al cerrar la tapa la notebook se suspende, como siempre."
            }
        }
    }
}
