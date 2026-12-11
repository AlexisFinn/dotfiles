import QtQuick
import Quickshell
import qs.core
import "Wave.js" as Wave

// The bar: three strips of print paper floating on a line of sea. The workspaces, the hour
// beside the mountain, and the gauges with the tray.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    Swell {
        y: parent.height - height
        width: parent.width
        height: 19
        period: 58
        rise: 9
        lead: 20
        fills: [Theme.foam, Theme.indigo, Theme.blue]
        step: [5, 6]
        clawed: false
        crown: 2
    }

    Panel {
        id: left
        x: 10
        y: 5
        padding: 9

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Repeater {
                model: Workspaces.list

                Stamp {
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
        y: 5

        Canvas {
            id: mountain
            anchors.verticalCenter: parent.verticalCenter
            width: 40
            height: 22

            Connections {
                target: Theme
                function onPaletteChanged() {
                    mountain.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                Wave.fuji(ctx, width / 2, height - 1, width - 4, height - 3, {
                    ink: Theme.ink,
                    indigo: Theme.blue,
                    foam: Theme.foam,
                    line: 1.2
                });
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(Clock.now, "HH:mm")
            font.family: Theme.valueFont
            font.pixelSize: 19
            font.weight: Font.Bold
            color: Theme.ink
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.labelFont
            font.pixelSize: 15
            font.italic: true
            color: Theme.textDim
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 5

        Tide {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        Tide {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        Tide {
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
