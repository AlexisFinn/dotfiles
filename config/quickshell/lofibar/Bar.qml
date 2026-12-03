import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "Lofi.js" as Lofi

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
    WlrLayershell.namespace: "lofibar"
    WlrLayershell.layer: preview ? WlrLayer.Overlay : WlrLayer.Top

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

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
        padding: 6

        FlipClock {
            anchors.verticalCenter: parent.verticalCenter
            time: Qt.formatDateTime(clock.date, "HH:mm")
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            // The cat sits at the end of the pane, past the date.
            rightPadding: 46
            text: Theme.locale.toString(clock.date, "dddd d MMMM")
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
            value: (Sys.diskAvailable / 1e9).toFixed(0) + " G"
        }

        Candle {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: (Sys.memUsed / 1073741824).toFixed(1) + " G"
        }

        Candle {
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
