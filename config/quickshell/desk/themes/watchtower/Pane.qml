import QtQuick

// One workspace as a window of the lookout cabin, with its name on the glass: dark when the
// workspace is empty, in a faint glow when it holds windows, bright yellow when it has the
// focus, and only its frame lit when it is displayed without the focus, more strongly on this
// screen than on another. An urgent one burns red and pulses.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    readonly property bool bright: shown && focused

    implicitWidth: Math.max(26, Math.ceil(name.implicitWidth) + 16)
    implicitHeight: 22
    anchors.verticalCenter: parent?.verticalCenter

    Rectangle {
        id: glass
        anchors.fill: parent
        radius: 2
        color: root.urgent ? Theme.ember : root.bright ? Theme.glow : root.occupied && !root.lit ? Theme.mixed(Theme.wall, Theme.glowDeep, 0.34) : Theme.night
        border.width: root.shown && !root.bright && !root.urgent ? 2 : 1
        border.color: root.urgent ? Theme.emberDeep : root.bright ? Theme.glowPale : root.shown ? Theme.glow : root.lit ? Theme.glowDeep : root.occupied ? Theme.mixed(Theme.wall, Theme.glowDeep, 0.6) : Theme.glass
        opacity: root.urgent ? pulse : 1

        property real pulse: 1
        SequentialAnimation on pulse {
            running: root.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 0.45; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        }
    }

    Text {
        id: name
        anchors.centerIn: parent
        text: root.label
        font.family: Theme.labelFont
        font.pixelSize: 12
        font.weight: root.shown || root.urgent ? Font.Bold : Font.DemiBold
        color: root.urgent ? Theme.moon : root.bright ? Theme.night : root.shown ? Theme.glow : root.lit ? Theme.glowDeep : root.occupied ? Theme.glowPale : Theme.faded(Theme.textDim, 0.7)
    }
}
