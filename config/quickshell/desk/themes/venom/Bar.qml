import QtQuick
import Quickshell
import qs.core

// The bar: three black plates with faceted corners. The workspaces are a row of teeth, the
// time stands on the middle plate, and the last one holds the facet gauges and the tray.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    Panel {
        id: left
        x: 8
        y: Theme.panelTop
        padding: 8
        spacing: 2
        seed: 2

        Repeater {
            model: Workspaces.list

            Fang {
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
        // Centred on the screen, or in the space left between the two other plates.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        y: Theme.panelTop
        padding: 18
        spacing: 10
        seed: 4

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(Clock.now, "HH:mm")
            font.family: Theme.titleFont
            font.pixelSize: 16
            font.weight: Font.ExtraBold
            font.letterSpacing: 1
            color: Theme.bone
        }

        Shard {
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 13
            family: "red"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.textFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.eyePale
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: Theme.panelTop
        spacing: 16
        seed: 7

        FacetGauge {
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        FacetGauge {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        FacetGauge {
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
