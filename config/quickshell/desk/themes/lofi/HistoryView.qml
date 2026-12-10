import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications
import "Lofi.js" as Lofi

// The history of notifications as a tall pane under a string of lights, the closed
// notifications listed from the newest down: each with the picture of its sender, or a bulb
// that burns red for a critical one.
Item {
    id: view

    // The pane stands `pad` inside the panel, which leaves room for its shadow.
    readonly property int pad: 12
    readonly property int inset: pad + 24
    readonly property real wireY: pad + 18

    implicitWidth: 440

    Sheet {
        anchors.fill: parent
        pad: view.pad
        radius: 14
        lampY: view.wireY + 10
        reach: 230
        wash: 0.16
    }

    Canvas {
        id: lights
        width: parent.width
        height: view.wireY + 40

        onWidthChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                lights.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Lofi.swags(ctx, view.pad + 16, width - view.pad - 16, view.wireY, {
                span: 130,
                sag: 8,
                radius: 4.4,
                wire: Theme.wire,
                pin: Theme.dusk,
                color: Theme.glow,
                deep: Theme.glowDeep
            });
        }
    }

    Text {
        id: title
        anchors.horizontalCenter: parent.horizontalCenter
        y: view.wireY + 40
        text: "Notifications"
        font.family: Theme.labelFont
        font.pixelSize: 15
        font.weight: Font.DemiBold
        font.letterSpacing: 2.5
        color: Theme.dusk
    }

    // Nothing to list: a bulb left unlit over a quiet word.
    Column {
        anchors.centerIn: parent
        visible: Notifications.history.length === 0
        spacing: 6

        Bulb {
            anchors.horizontalCenter: parent.horizontalCenter
            stage: 1
        }

        Text {
            text: "Rien n'a troublé la soirée"
            font.family: Theme.valueFont
            font.pixelSize: 15
            font.italic: true
            color: Theme.textDim
        }
    }

    ListView {
        id: list
        x: view.inset
        y: title.y + title.height + 16
        width: parent.width - 2 * x
        height: clear.y - 12 - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.history

        delegate: Item {
            id: entry

            required property var modelData
            required property int index

            width: list.width
            height: lines.implicitHeight + 22

            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                color: Theme.faded(Theme.dusk, 0.13)
            }

            IconImage {
                id: picture
                x: 1
                y: 12
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Bulb {
                y: 11
                visible: !picture.visible
                stage: 2
                halo: entry.modelData.critical
                tint: entry.modelData.critical ? Theme.alert : Theme.glow
                tintDeep: entry.modelData.critical ? Theme.alertDeep : Theme.glowDeep
            }

            Column {
                id: lines
                x: 38
                y: 10
                width: parent.width - x
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.Bold
                    color: entry.modelData.critical ? Theme.alert : Theme.text
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    font.italic: true
                    color: Theme.textDim
                }

                Text {
                    topPadding: 1
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.labelFont
                    font.pixelSize: 10
                    font.letterSpacing: 0.6
                    color: Theme.textDim
                    opacity: 0.65
                }
            }
        }
    }

    // The action that empties the history: a patch edged with dusk.
    Rectangle {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - view.pad - height - 14
        width: label.implicitWidth + 28
        height: 26
        radius: 7
        visible: Notifications.history.length > 0
        color: Theme.faded(Theme.dusk, press.containsMouse ? 0.16 : 0.07)
        border.width: 1
        border.color: Theme.faded(Theme.dusk, press.containsMouse ? 0.5 : 0.25)

        Text {
            id: label
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 1
            text: "tout effacer"
            font.family: Theme.labelFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.letterSpacing: 1.5
            color: Theme.dusk
        }

        MouseArea {
            id: press
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            onClicked: Notifications.clearHistory()
        }
    }
}
