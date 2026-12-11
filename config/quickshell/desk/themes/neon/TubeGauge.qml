import QtQuick

// A gauge as a row of short neon tubes under its name and its reading: one more tube lights up
// for each `count`th of `fraction`. From `alertAbove` the lit tubes and the reading turn red.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85
    property int count: 8
    property int segment: 8
    property color color: Theme.cyan

    readonly property bool alerting: fraction >= alertAbove
    // How many tubes are lit: a whole number, so that nothing changes between two steps.
    readonly property int load: Math.round(Math.min(Math.max(fraction, 0), 1) * count)
    readonly property color tint: alerting ? Theme.alert : color

    implicitWidth: tubes.width
    implicitHeight: Theme.panelHeight

    Text {
        y: 5
        text: root.label
        font.family: Theme.textFont
        font.pixelSize: 11
        color: Theme.textDim
    }

    Text {
        anchors.right: parent.right
        y: 4
        text: root.value
        font.family: Theme.textFont
        font.pixelSize: 12
        font.weight: Font.DemiBold
        color: root.alerting ? Qt.lighter(Theme.alert, 1.3) : Theme.text
    }

    Row {
        id: tubes
        y: parent.height - 10
        spacing: 3

        Repeater {
            model: root.count

            Tube {
                required property int index
                width: root.segment
                height: 3
                color: root.tint
                lit: index < root.load ? 1 : 0
            }
        }
    }
}
