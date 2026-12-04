import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import "Rune.js" as Rune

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
    WlrLayershell.namespace: "runebar"
    WlrLayershell.layer: preview ? WlrLayer.Overlay : WlrLayer.Top

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    BridgeStrip {
        anchors.fill: parent
        // The bridge lands behind the last stone of the path, behind the posts of the cottage
        // and under the edge of the slab.
        spans: [[path.x + path.width - 3, lodge.x + lodge.margin + lodge.overhang + 2], [lodge.x + lodge.width - lodge.margin - lodge.overhang - 2, right.x + 5]]
    }

    // The path: one paving stone per workspace, set a little out of line.
    Row {
        id: path
        x: 10
        y: Theme.panelTop
        height: Theme.panelHeight
        spacing: 5

        Repeater {
            model: bar.workspaces

            Stone {
                required property var modelData
                required property int index
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: index % 2 ? 1.5 : -1.5
                seed: modelData.id * 2.7 + 1
                label: modelData.name
                shown: modelData.active && modelData.monitor?.name === bar.screen.name
                lit: modelData.active
                focused: modelData.focused
                occupied: modelData.toplevels.values.length > 0
                urgent: modelData.urgent
            }
        }
    }

    // Grass grows at the foot of the stones.
    Canvas {
        id: verge
        x: 0
        y: parent.height - height
        width: path.x + path.width + 10
        height: 9

        onWidthChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Rune.grass(ctx, 3, width - 3, () => height + 1, 8, 3.4, 5, Theme.grassTones);
        }
    }

    Lodge {
        id: lodge
        // Centred on the screen, or in the space left between the path and the slab.
        x: bar.compact ? (path.x + path.width + right.x - width) / 2 : (parent.width - width) / 2

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.family: Theme.valueFont
            font.pixelSize: 20
            font.weight: Font.Bold
            color: Theme.lampCore
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 5
            height: 5
            radius: 1
            rotation: 45
            color: Theme.gold
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Theme.locale.toString(clock.date, "dddd d MMMM")
            font.family: Theme.valueFont
            font.italic: true
            font.pixelSize: 15
            color: Theme.text
        }
    }

    Slab {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 9
        y: Theme.panelTop
        seed: 4

        RuneGauge {
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: (Sys.diskAvailable / 1e9).toFixed(0) + " G"
        }

        RuneGauge {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: (Sys.memUsed / 1073741824).toFixed(1) + " G"
        }

        RuneGauge {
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
