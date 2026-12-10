import QtQuick

// A polished brass nameplate, screwed at both ends, with its label engraved. Its shadow falls
// outside, to the right and below.
Item {
    id: root

    property string label

    implicitWidth: engraving.implicitWidth + 68
    implicitHeight: 30

    Rectangle {
        x: 2
        y: 3
        width: parent.width
        height: parent.height
        radius: 4
        color: "black"
        opacity: 0.55
    }

    Rectangle {
        anchors.fill: parent
        radius: 4
        border.width: 1
        border.color: Qt.rgba(0.1, 0.06, 0.02, 0.9)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.hsla(0.118, 0.66, 0.68, 1) }
            GradientStop { position: 0.14; color: Qt.hsla(0.115, 0.52, 0.56, 1) }
            GradientStop { position: 0.6; color: Qt.hsla(0.11, 0.48, 0.45, 1) }
            GradientStop { position: 1; color: Qt.hsla(0.1, 0.5, 0.28, 1) }
        }
    }

    // The wear of old brass, over the polish.
    Image {
        anchors.fill: parent
        anchors.margins: 2
        source: Qt.resolvedUrl("assets/bar.jpg")
        mipmap: true
        opacity: 0.2
    }

    Rectangle {
        x: 4
        y: 1.5
        width: parent.width - 8
        height: 1
        color: Qt.rgba(1, 0.96, 0.8, 0.55)
    }

    Screw {
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        turn: 35
    }

    Screw {
        x: parent.width - 18
        anchors.verticalCenter: parent.verticalCenter
        turn: -20
    }

    Text {
        id: engraving
        anchors.centerIn: parent
        text: root.label
        font.family: Theme.labelFont
        font.pixelSize: 14
        font.letterSpacing: 1.5
        font.bold: true
        color: Theme.engraved
        style: Text.Raised
        styleColor: Qt.rgba(1, 0.95, 0.75, 0.35)
    }
}
