import QtQuick

// A gauge of the bar: a fire danger dial with its name and its reading beside it. From
// `alertAbove` the needle and the reading turn to ember.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85

    readonly property bool alerting: fraction >= alertAbove

    implicitWidth: dial.width + 6 + reading.implicitWidth
    implicitHeight: Theme.panelHeight

    DangerDial {
        id: dial
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 1
        width: 34
        fraction: root.fraction
        alerting: root.alerting
    }

    Column {
        id: reading
        anchors.left: dial.right
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: -2

        Text {
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 9
            font.weight: Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1
            color: Theme.textDim
        }

        Text {
            text: root.value
            font.family: Theme.valueFont
            font.pixelSize: 13
            font.weight: Font.Bold
            color: root.alerting ? Theme.ember : Theme.text
        }
    }
}
