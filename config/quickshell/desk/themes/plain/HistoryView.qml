import QtQuick
import qs.core
import qs.services.notifications

// The history of notifications as a plain pane: a title, a way to empty it, and the closed
// notifications from the newest down.
Rectangle {
    id: pane

    implicitWidth: 420
    radius: 12
    color: Plain.pane
    border.width: 1
    border.color: Plain.edge

    Text {
        id: title
        x: 18
        y: 14
        text: "Notifications"
        font.family: Plain.font
        font.pixelSize: 15
        font.weight: Font.DemiBold
        color: Plain.foreground
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.verticalCenter: title.verticalCenter
        visible: Notifications.history.length > 0
        text: "Tout effacer"
        font.family: Plain.font
        font.pixelSize: 12
        color: Plain.accent

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            onClicked: Notifications.clearHistory()
        }
    }

    Text {
        anchors.centerIn: parent
        visible: Notifications.history.length === 0
        text: "Rien à signaler"
        font.family: Plain.font
        font.pixelSize: 13
        color: Plain.dim
    }

    ListView {
        anchors.fill: parent
        anchors.topMargin: 46
        anchors.margins: 12
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.history

        delegate: Rectangle {
            id: entry

            required property var modelData

            width: ListView.view.width
            height: lines.implicitHeight + 16
            radius: 8
            color: Qt.rgba(Plain.foreground.r, Plain.foreground.g, Plain.foreground.b, 0.05)

            Column {
                id: lines
                x: 12
                y: 8
                width: parent.width - 24
                spacing: 2

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Plain.font
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    color: entry.modelData.critical ? Plain.alert : Plain.foreground
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Plain.font
                    font.pixelSize: 12
                    color: Plain.dim
                }

                Text {
                    text: entry.modelData.app + "  ·  " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Plain.font
                    font.pixelSize: 11
                    color: Plain.dim
                    opacity: 0.7
                }
            }
        }
    }
}
