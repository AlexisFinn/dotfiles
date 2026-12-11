import QtQuick

// A gauge of the suit: a reserve of `count` notches under its name and its reading, lit one by
// one as `fraction` goes from 0 to 1, in the colours of the jellyfish from the first notch to
// the last. From `alertAbove` the lit notches and the reading turn red.
Item {
    id: root

    property string label
    property string value
    property real fraction: 0
    property real alertAbove: 0.85
    property int count: 10
    property int notch: 8

    readonly property bool alerting: fraction >= alertAbove
    // How many notches are lit: a whole number, so that nothing changes between two steps.
    readonly property int load: Math.round(Math.min(Math.max(fraction, 0), 1) * count)

    implicitWidth: notches.width
    implicitHeight: Theme.panelHeight

    Text {
        y: 4
        text: root.label
        font.family: Theme.labelFont
        font.pixelSize: 10
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 0.8
        color: Theme.textDim
    }

    Text {
        anchors.right: parent.right
        y: 3
        text: root.value
        font.family: Theme.valueFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.alerting ? Theme.alert : Theme.cream
    }

    Row {
        id: notches
        y: parent.height - 11
        spacing: 2

        Repeater {
            model: root.count

            Rectangle {
                required property int index
                readonly property bool lit: index < root.load
                width: root.notch
                height: 5
                color: !lit ? Theme.hollow : root.alerting ? Theme.alert : Theme.spectrumAt(index / (root.count - 1))
                border.width: lit ? 0 : 1
                border.color: Theme.faded(Theme.cream, 0.28)
            }
        }
    }
}
