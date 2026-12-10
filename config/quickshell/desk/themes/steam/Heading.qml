import QtQuick

// The title of a panel, in gilt capitals between two engraved rules.
Item {
    id: root

    property alias text: title.text

    implicitHeight: 22

    Text {
        id: title
        anchors.centerIn: parent
        font.family: Theme.labelFont
        font.pixelSize: 16
        font.letterSpacing: 3
        color: Theme.gilt
        style: Text.Raised
        styleColor: Qt.rgba(0, 0, 0, 0.8)
    }

    Repeater {
        model: [0, title.x + title.width + 14]

        Item {
            required property real modelData
            x: modelData
            y: root.height / 2
            width: title.x - 14
            height: 2

            Rectangle {
                width: parent.width
                height: 1
                color: Qt.rgba(0, 0, 0, 0.6)
            }

            Rectangle {
                y: 1
                width: parent.width
                height: 1
                color: Qt.rgba(Theme.gilt.r, Theme.gilt.g, Theme.gilt.b, 0.35)
            }
        }
    }
}
