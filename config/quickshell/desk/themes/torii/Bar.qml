import QtQuick
import Quickshell
import qs.core

// The bar: panes for the workspaces, the shrine gate for the time, and the snow-capped gauges
// with the tray, along a branch in bloom.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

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
                model: Workspaces.list

                Patch {
                    required property var modelData
                    label: modelData.name
                    shown: Workspaces.shownOn(modelData, bar.screenName)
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
            text: Qt.formatDateTime(Clock.now, "HH:mm")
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
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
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
            value: Sys.diskText
        }

        SnowPost {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        SnowPost {
            visible: !bar.compact
            label: "proc"
            fraction: Sys.cpu
            alertAbove: 0.9
            value: Sys.cpuText
        }

        // The bell stands only where this shell keeps the notifications.
        Loader {
            anchors.verticalCenter: parent.verticalCenter
            active: Settings.standalone
            visible: active
            sourceComponent: Bell {}
        }

        Tray {
            anchors.verticalCenter: parent.verticalCenter
            window: bar.window
        }
    }
}
