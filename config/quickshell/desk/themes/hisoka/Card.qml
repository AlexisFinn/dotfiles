import QtQuick

// The face of a playing card: cream, with its rank over its suit in the upper left corner and
// again, upside down, in the lower right one. A `quad` card bears them in all four corners.
// What is put in the card lies on its face.
Item {
    id: root

    property string rank: "A"
    property int suit: 0
    property bool quad: false
    property bool indexed: true
    property int indexSize: 22
    property real radius: 14
    property color edge: Theme.cardShade
    // How far the shadow of the card falls; 0 for a card that casts none.
    property int lift: 4

    default property alias content: face.data

    component Index: Column {
        spacing: -root.indexSize * 0.22

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.rank
            font.family: Theme.valueFont
            font.pixelSize: root.indexSize
            font.weight: Font.Bold
            color: Theme.suitColor(root.suit)
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Theme.suit(root.suit)
            font.family: Theme.suitFont
            font.pixelSize: root.indexSize * 0.95
            color: Theme.suitColor(root.suit)
        }
    }

    Rectangle {
        x: root.lift * 0.5
        y: root.lift
        width: parent.width
        height: parent.height
        radius: root.radius
        color: "black"
        opacity: 0.4
        visible: root.lift > 0
    }

    Rectangle {
        id: face
        anchors.fill: parent
        radius: root.radius
        color: Theme.card
        border.width: 1.5
        border.color: root.edge

        Index {
            x: root.indexSize * 0.6
            y: root.indexSize * 0.4
            visible: root.indexed
        }

        Index {
            x: parent.width - width - root.indexSize * 0.6
            y: parent.height - height - root.indexSize * 0.4
            rotation: 180
            visible: root.indexed
        }

        Index {
            x: parent.width - width - root.indexSize * 0.6
            y: root.indexSize * 0.4
            visible: root.indexed && root.quad
        }

        Index {
            x: root.indexSize * 0.6
            y: parent.height - height - root.indexSize * 0.4
            rotation: 180
            visible: root.indexed && root.quad
        }
    }
}
