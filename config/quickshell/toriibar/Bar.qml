import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

PanelWindow {
    id: bar

    // Preview mode lays the bar over the bottom of the screen without reserving any space.
    property bool preview: false

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    readonly property var workspaces: [...Hyprland.workspaces.values].filter(w => w.id > 0).sort((a, b) => a.id - b.id)

    anchors {
        top: !preview
        bottom: preview
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: preview ? 0 : Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "toriibar"
    WlrLayershell.layer: preview ? WlrLayer.Overlay : WlrLayer.Top

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    BranchStrip {
        anchors.fill: parent
        level: left.y + left.height / 2
        // The branch slips a little under the edge of each beam and behind the posts of the gate.
        spans: [[left.x + left.width - 4, gate.x + gate.overhang + 3], [gate.x + gate.width - gate.overhang - 3, right.x + 4]]
    }

    Panel {
        id: left
        x: 8
        y: Theme.panelTop
        padding: 8
        seed: 1

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3

            Repeater {
                model: bar.workspaces

                Patch {
                    required property var modelData
                    label: modelData.name
                    shown: modelData.active && modelData.monitor?.name === bar.screen.name
                    lit: modelData.active
                    focused: modelData.focused
                    occupied: modelData.toplevels.values.length > 0
                    urgent: modelData.urgent
                }
            }
        }
    }

    Gate {
        id: gate
        // Centred on the screen, or in the space left between the two beams.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.family: Theme.valueFont
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.snow
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 5
            height: 5
            radius: 1
            rotation: 45
            color: Theme.crimson
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Theme.locale.toString(clock.date, "dddd d MMMM")
            font.family: Theme.valueFont
            font.italic: true
            font.pixelSize: 15
            color: Theme.textDim
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: Theme.panelTop
        seed: 4

        SnowPost {
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: (Sys.diskAvailable / 1e9).toFixed(0) + " G"
        }

        SnowPost {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: (Sys.memUsed / 1073741824).toFixed(1) + " G"
        }

        SnowPost {
            visible: !bar.compact
            label: "proc"
            fraction: Sys.cpu
            alertAbove: 0.9
            value: Math.round(Sys.cpu * 100) + " %"
        }

        Tray {
            anchors.verticalCenter: parent.verticalCenter
            window: bar
        }
    }
}
