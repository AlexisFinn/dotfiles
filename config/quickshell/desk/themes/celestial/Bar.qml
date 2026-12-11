import QtQuick
import Quickshell
import qs.core

// The bar: the workspaces as a constellation, the time and the date as the legend of the
// chart, and the gauges as moons with the tray, along a graduated rule.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    // The workspaces the constellation shows.
    property var workspaces: Workspaces.list

    implicitHeight: Theme.barHeight

    RuleStrip {
        anchors.fill: parent
        level: left.y + left.height / 2 - 1
        spans: [[left.x + left.width + 5, legend.x - 5], [legend.x + legend.width + 5, right.x - 5]]
    }

    Panel {
        id: left
        x: 8
        y: Theme.panelTop
        padding: 8

        Constellation {
            model: bar.workspaces
            screenName: bar.screenName
        }
    }

    Panel {
        id: legend
        // Centred on the screen, or in the space left between the two other cartouches.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        y: Theme.panelTop
        padding: 18
        spacing: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(Clock.now, "HH:mm")
            font.family: Theme.font
            font.pixelSize: 19
            font.weight: Font.Light
            font.letterSpacing: 2
            color: Theme.goldPale
        }

        Star {
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            turn: 0.2
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Clock.locale.toString(Clock.now, "dddd d MMMM")
            font.family: Theme.font
            font.pixelSize: 11
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 2.4
            color: Theme.text
        }
    }

    Panel {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: Theme.panelTop

        MoonGauge {
            visible: !bar.compact
            label: "disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        MoonGauge {
            visible: !bar.compact
            label: "mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        MoonGauge {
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
