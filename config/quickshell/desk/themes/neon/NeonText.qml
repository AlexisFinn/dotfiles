import QtQuick

// A word written in neon tubes. Without current its letters are of `glass`; as `lit` goes to 1
// they take their colour with a white-hot heart, and their light falls on the casing behind.
Item {
    id: word

    property string text
    property color color: Theme.ember
    property color glass: Theme.dead
    property real lit: 1
    property alias font: bright.font

    implicitWidth: bright.implicitWidth
    implicitHeight: bright.implicitHeight

    Rectangle {
        anchors.centerIn: parent
        width: parent.width + 16
        height: parent.height + 4
        radius: height / 2
        visible: word.lit > 0
        opacity: word.lit
        color: Theme.faded(word.color, 0.07)

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            anchors.topMargin: 3
            anchors.bottomMargin: 3
            radius: height / 2
            color: Theme.faded(word.color, 0.09)
        }
    }

    Text {
        anchors.fill: parent
        visible: word.lit < 1
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: word.text
        font: bright.font
        color: word.glass
    }

    Text {
        id: bright
        anchors.fill: parent
        visible: word.lit > 0
        opacity: word.lit
        elide: Text.ElideRight
        textFormat: Text.PlainText
        text: word.text
        font.family: Theme.tubeFont
        font.weight: Font.Bold
        color: Theme.hot(word.color)
        style: Text.Outline
        styleColor: Theme.faded(word.color, 0.75)
    }
}
