import QtQuick
import Quickshell
import qs.core

// The bar: panes for the workspaces, the time, and the wreath gauges with the tray, along
// a vine.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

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

    Panel {
        id: middle
        // Centred on the screen, or in the space left between the two other panes.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            textFormat: Text.StyledText
            text: Qt.formatDateTime(Clock.now, "HH") + "<font color=\"" + Theme.petal + "\">:</font>" + Qt.formatDateTime(Clock.now, "mm")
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
        anchors.verticalCenter: parent.verticalCenter
        // The wreaths stand taller than the pane.
        z: 1

        Wreath {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        Wreath {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        Wreath {
            anchors.verticalCenter: parent.verticalCenter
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
