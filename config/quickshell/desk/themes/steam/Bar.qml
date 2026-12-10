import QtQuick
import Quickshell
import qs.core

// The bar: three riveted consoles on a copper pipe, for the workspaces, the time in Nixie
// tubes, and the dials with the tray.
Item {
    id: bar

    readonly property var window: QsWindow.window
    readonly property string screenName: window?.screen?.name ?? ""

    // Narrow screens keep only the workspaces, the clock and the tray.
    readonly property bool compact: width < 1500

    implicitHeight: Theme.barHeight

    Pipe {
        x: 0
        width: parent.width
        height: 11
        anchors.verticalCenter: parent.verticalCenter
    }

    Repeater {
        model: [[left, middle], [middle, right]]

        PipeFittings {
            required property var modelData
            x: modelData[0].x + modelData[0].width + 5
            width: modelData[1].x - 5 - x
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Console {
        id: left
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        flangeLeft: false

        Repeater {
            model: Workspaces.list

            Plaque {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                label: modelData.name
                shown: Workspaces.shownOn(modelData, bar.screenName)
                lit: modelData.active
                focused: modelData.focused
                occupied: modelData.toplevels.values.length > 0
                urgent: modelData.urgent
            }
        }
    }

    Console {
        id: middle
        // Centred on the screen, or in the space left between the two other consoles.
        x: bar.compact ? (left.x + left.width + right.x - width) / 2 : (parent.width - width) / 2
        anchors.verticalCenter: parent.verticalCenter

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Repeater {
                model: Qt.formatDateTime(Clock.now, "HH:mm").split("")

                Nixie {
                    required property string modelData
                    character: modelData
                    implicitWidth: modelData === ":" ? 9 : 17
                }
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: date.implicitWidth + 14
            height: 21
            radius: 3
            border.width: 1
            border.color: Qt.rgba(0, 0, 0, 0.5)
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.lighter(Theme.bronze, 1.15) }
                GradientStop { position: 1; color: Qt.darker(Theme.bronze, 1.5) }
            }

            Text {
                id: date
                anchors.centerIn: parent
                text: Clock.locale.toString(Clock.now, "ddd d MMM").replace(/\./g, "").replace(/(^|\s)\S/g, c => c.toUpperCase())
                font.family: Theme.labelFont
                font.pixelSize: 14
                font.letterSpacing: 0.6
                color: Theme.cream
            }
        }
    }

    Console {
        id: right
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        flangeRight: false

        Dial {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "Disque"
            fraction: Sys.diskFraction
            alertAbove: 0.9
            value: Sys.diskText
        }

        Dial {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "Mém"
            fraction: Sys.memFraction
            value: Sys.memText
        }

        Dial {
            anchors.verticalCenter: parent.verticalCenter
            visible: !bar.compact
            label: "Proc"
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
