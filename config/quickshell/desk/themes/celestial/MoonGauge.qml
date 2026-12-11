import QtQuick

// A gauge as a moon with its name and reading beside it: the moon waxes as `fraction` goes
// from 0 to 1. From `alertAbove` the moon and the reading turn red.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85

    readonly property bool alerting: fraction >= alertAbove

    implicitWidth: moon.width + 7 + reading.implicitWidth
    implicitHeight: Theme.panelHeight

    Moon {
        id: moon
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22
        phase: root.fraction
        tone: root.alerting ? Theme.alert : Theme.goldPale
    }

    Column {
        id: reading
        anchors.left: moon.right
        anchors.leftMargin: 7
        anchors.verticalCenter: parent.verticalCenter
        spacing: -1

        Text {
            text: root.label
            font.family: Theme.font
            font.pixelSize: 9
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.6
            color: Theme.textDim
        }

        Text {
            text: root.value
            font.family: Theme.font
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.alerting ? Theme.alert : Theme.text
        }
    }
}
