import QtQuick
import Quickshell
import qs.core

// The bar: signs hanging from a cable slung across the screen. One small sign per workspace, an
// amber one in green metal for the time, and a casing for the tube gauges and the tray.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    CableStrip {
        anchors.fill: parent
    }

    Row {
        id: left
        x: 10
        y: Theme.panelTop
        spacing: 5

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

    Panel {
        id: clock
        // Centred on the screen, or in the space left between the two other groups.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        y: Theme.panelTop
        padding: 16
        tone: Theme.verdigris
        edge: Theme.verdigrisLight

        NeonText {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            text: Qt.formatDateTime(Clock.now, "HH:mm")
            color: Theme.amber
            font.pixelSize: 18
            font.letterSpacing: 1.5
        }

        Tube {
            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: 14
            color: Theme.ember
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.textFont
            font.pixelSize: 14
            font.weight: Font.Medium
            color: Qt.lighter(Theme.amber, 1.35)
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: Theme.panelTop
        spacing: 16

        TubeGauge {
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        TubeGauge {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        TubeGauge {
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
