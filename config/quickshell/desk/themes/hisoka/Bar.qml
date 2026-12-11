import QtQuick
import Quickshell
import qs.core

// The bar: three slabs of night. The workspaces as small cards, the hour between the star
// and the tear, and the gauges as strands of gum with the tray.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    Panel {
        id: left
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        padding: 8

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Repeater {
                model: Workspaces.list

                Tab {
                    required property var modelData
                    required property int index
                    label: modelData.name
                    suit: index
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
        padding: 16

        Star {
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(Clock.now, "HH:mm")
            font.family: Theme.valueFont
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.text
        }

        Tear {
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: Theme.textDim
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        Strand {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        Strand {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        Strand {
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
