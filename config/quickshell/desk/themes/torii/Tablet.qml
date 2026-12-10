import QtQuick

// A wooden tablet that bears a title: dark timber edged with ice, with a hairline of crimson
// cut just inside its edge.
Rectangle {
    id: root

    property alias text: label.text

    implicitWidth: Math.max(200, label.implicitWidth + 56)
    implicitHeight: 38
    radius: 3
    color: Theme.timberDeep
    border.width: 1
    border.color: Theme.faded(Theme.ice, 0.5)

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: 2
        color: "transparent"
        border.width: 1
        border.color: Theme.faded(Theme.crimson, 0.55)
    }

    Text {
        id: label
        anchors.centerIn: parent
        font.family: Theme.labelFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 3
        color: Theme.snow
    }
}
