import QtQuick
import Quickshell
import qs.core

// The bar: a lookout cabin whose windows are the workspaces, a ranger sign for the time, and a
// board of fire danger dials with the tray, over the ranges and the pines that run along its
// lower edge.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    RidgeStrip {
        y: parent.height - height
        width: parent.width
        height: 40
        clearings: [[left.x, left.x + left.width], [sign.x, sign.x + sign.width], [right.x, right.x + right.width]]
    }

    Lookout {
        id: left
        x: 6

        Repeater {
            model: Workspaces.list

            Pane {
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

    SignBoard {
        id: sign
        // Centred on the screen, or in the space left between the cabin and the dials.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        hang: Theme.panelTop
        boardHeight: Theme.panelHeight

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(Clock.now, "HH:mm")
            font.family: Theme.valueFont
            font.pixelSize: 18
            font.weight: Font.Black
            color: Theme.glow
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.5
            color: Theme.text
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: Theme.panelTop

        Gauge {
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        Gauge {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        Gauge {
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
