import QtQuick

// One workspace: a jellyfish beside its name. An empty one is a mere point of cream and an
// occupied one the outline of a bell; the one on display lights up in the colours of the
// jellyfish, with its tentacles and a stroke under its name when it has the focus. An urgent
// one is all red and pulses.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    readonly property bool alive: (shown && focused) || urgent

    implicitWidth: content.implicitWidth + 8
    implicitHeight: Theme.panelHeight

    opacity: urgent ? pulse : 1

    property real pulse: 1
    SequentialAnimation on pulse {
        running: root.urgent
        loops: Animation.Infinite
        NumberAnimation { to: 0.4; duration: 700; easing.type: Easing.InOutSine }
        NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 3

        Medusa {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 2
            stage: root.alive ? 3 : root.lit ? 2 : root.occupied ? 1 : 0
            tones: root.urgent ? Theme.alertTones : root.lit ? Theme.spectrum : Theme.creamTones
            opacity: root.shown || root.urgent ? 1 : root.lit ? 0.7 : root.occupied ? 0.8 : 0.5
        }

        Text {
            id: name
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: root.shown ? Font.Bold : Font.Medium
            color: root.urgent ? Theme.alert : root.shown ? Theme.cream : root.occupied ? Theme.faded(Theme.cream, 0.78) : Theme.faded(Theme.textDim, 0.7)
        }
    }

    SpectrumBar {
        x: content.x + name.x
        y: parent.height - 6
        width: name.width
        height: 2
        visible: root.shown && root.focused && !root.urgent
    }
}
