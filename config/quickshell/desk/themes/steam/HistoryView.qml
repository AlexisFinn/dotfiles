import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications

// The history of notifications as a tall riveted plate. A copper pipe runs down its left side
// and feeds one pilot lamp per closed notification, the newest at the top, red for a critical
// one. A brass nameplate at the foot empties the history.
Item {
    id: panel

    // The plate stands `pad` inside the panel, which leaves room for its shadow.
    readonly property int pad: 8

    // Where the pipe runs, from the left of the panel to its axis.
    readonly property real pipeX: pad + 31
    readonly property real pipeWidth: 7

    implicitWidth: 440

    Plate {
        id: plate
        anchors.fill: parent
        anchors.margins: panel.pad
    }

    // The pipe lies on its side in its own frame, lit edge to the left once stood up.
    Pipe {
        readonly property real run: plate.height - 2 * plate.rim
        x: panel.pipeX - run / 2
        y: panel.height / 2 - panel.pipeWidth / 2
        width: run
        height: panel.pipeWidth
        rotation: -90
    }

    // The flanges where the pipe goes through the bezel.
    Repeater {
        model: [panel.pad + plate.rim, panel.height - panel.pad - plate.rim - 6]

        Rectangle {
            required property real modelData
            x: panel.pipeX - width / 2
            y: modelData
            width: 17
            height: 6
            radius: 1.5
            border.width: 1
            border.color: Theme.ironDark
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.brassDark }
                GradientStop { position: 0.3; color: Theme.brassLight }
                GradientStop { position: 0.6; color: Theme.brass }
                GradientStop { position: 1; color: Theme.brassDark }
            }
        }
    }

    Heading {
        id: heading
        x: panel.pipeX + 22
        y: panel.pad + 24
        width: parent.width - x - panel.pad - 24
        text: "Notifications"
    }

    Text {
        x: heading.x
        width: heading.width
        anchors.verticalCenter: parent.verticalCenter
        visible: Notifications.history.length === 0
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: "Rien à signaler en salle des machines"
        font.family: Theme.valueFont
        font.pixelSize: 15
        font.italic: true
        color: Theme.gilt
        opacity: 0.6
    }

    ListView {
        id: list

        // Where the pipe runs, in the frame of an entry.
        readonly property real pipeX: panel.pipeX - x

        x: panel.pad + 14
        y: heading.y + heading.height + 12
        width: parent.width - x - panel.pad - 22
        height: clear.y - 14 - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.history

        delegate: Item {
            id: entry

            required property var modelData
            readonly property real lampY: 17

            width: list.width
            height: lines.implicitHeight + 20

            // The branch that feeds the lamp, from a bronze collar on the pipe.
            Rectangle {
                x: list.pipeX
                y: entry.lampY - 1.5
                width: lamp.x - x + 2
                height: 3
                gradient: Gradient {
                    GradientStop { position: 0; color: Theme.brassLight }
                    GradientStop { position: 0.5; color: Theme.brass }
                    GradientStop { position: 1; color: Theme.brassDark }
                }
            }

            Rectangle {
                x: list.pipeX - width / 2
                y: entry.lampY - height / 2
                width: panel.pipeWidth + 4
                height: 9
                radius: 1.5
                border.width: 1
                border.color: Qt.rgba(0, 0, 0, 0.6)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Qt.darker(Theme.bronze, 1.8) }
                    GradientStop { position: 0.3; color: Qt.lighter(Theme.bronze, 1.6) }
                    GradientStop { position: 0.55; color: Theme.bronze }
                    GradientStop { position: 1; color: Qt.darker(Theme.bronze, 1.8) }
                }
            }

            Lamp {
                id: lamp
                x: list.pipeX + 17
                y: entry.lampY - height / 2
                tint: entry.modelData.critical ? Theme.alert : Theme.glow
                level: entry.modelData.critical ? 1 : 0.45
            }

            IconImage {
                id: picture
                x: lamp.x + 19
                y: 8
                implicitSize: 22
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Chime {
                x: picture.x + 1
                y: 8
                visible: !picture.visible
            }

            Column {
                id: lines
                x: picture.x + 32
                y: 7
                width: parent.width - x
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 16
                    font.letterSpacing: 0.6
                    color: entry.modelData.critical ? Theme.alert : Theme.gilt
                    style: Text.Raised
                    styleColor: Qt.rgba(0, 0, 0, 0.8)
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
                    color: Theme.cream
                    opacity: 0.85
                }

                Text {
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.valueFont
                    font.pixelSize: 11
                    font.italic: true
                    color: Theme.brassLight
                    opacity: 0.8
                }
            }

            // An engraved groove under each entry.
            Rectangle {
                x: lamp.x
                y: parent.height - 1
                width: parent.width - x
                height: 1
                color: Qt.rgba(0, 0, 0, 0.35)
            }
        }
    }

    Nameplate {
        id: clear
        x: heading.x + (heading.width - width) / 2
        y: parent.height - panel.pad - height - 22
        visible: Notifications.history.length > 0
        label: "Tout effacer"

        MouseArea {
            anchors.fill: parent
            onClicked: Notifications.clearHistory()
        }
    }
}
