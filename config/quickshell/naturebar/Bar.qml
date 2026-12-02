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
    WlrLayershell.namespace: "naturebar"
    WlrLayershell.layer: preview ? WlrLayer.Overlay : WlrLayer.Top

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    VineStrip {
        anchors.fill: parent
        // The vine slips a little under the edge of each pane.
        spans: [[left.x + left.width - 6, middle.x + 6], [middle.x + middle.width - 6, right.x + 6]]
    }

    Panel {
        id: left
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        padding: 8

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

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

    Panel {
        id: middle
        // Centred on the screen, or in the space left between the two other panes.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            textFormat: Text.StyledText
            text: Qt.formatDateTime(clock.date, "HH") + "<font color=\"" + Theme.petal + "\">:</font>" + Qt.formatDateTime(clock.date, "mm")
            font.family: Theme.labelFont
            font.pixelSize: 19
            font.weight: Font.DemiBold
            color: Theme.text
        }

        Sprout {
            anchors.verticalCenter: parent.verticalCenter
            stage: 2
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
        anchors.verticalCenter: parent.verticalCenter
        // The wreaths stand taller than the pane.
        z: 1

        Wreath {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: (Sys.diskAvailable / 1e9).toFixed(0) + " G"
        }

        Wreath {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: (Sys.memUsed / 1073741824).toFixed(1) + " G"
        }

        Wreath {
            anchors.verticalCenter: parent.verticalCenter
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
