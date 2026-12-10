import QtQuick
import Quickshell
import qs.core
import "Lofi.js" as Lofi

// The bar: panes for the workspaces, a flip clock, and the candle gauges with the tray, under
// a string of lights.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    LightString {
        anchors.fill: parent
        // The wire slips a little under the edge of each pane.
        spans: [[left.x + left.width - 4, middle.x + 4], [middle.x + middle.width - 4, right.x + 4]]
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
        padding: 6

        FlipClock {
            anchors.verticalCenter: parent.verticalCenter
            time: Qt.formatDateTime(Clock.now, "HH:mm")
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            // The cat sits at the end of the pane, past the date.
            rightPadding: 46
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.valueFont
            font.italic: true
            font.pixelSize: 15
            color: Theme.textDim
        }
    }

    // The cat sits on the lower edge of the clock pane, its tail trailing below.
    Canvas {
        id: cat
        x: middle.x + middle.width - 46
        width: 60
        height: parent.height

        // The cat is drawn 30 wide and enlarged about the middle of its seat.
        readonly property real zoom: 1.2

        Connections {
            target: Theme
            function onPaletteChanged() {
                cat.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const seat = middle.y + middle.height - 1;
            ctx.translate(18, seat);
            ctx.scale(zoom, zoom);
            Lofi.cat(ctx, -15, 0, (height - seat - 2) / zoom, 12, Theme.fur, Theme.furLight);
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        // The flames stand taller than the pane.
        z: 1

        Candle {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        Candle {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        Candle {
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
