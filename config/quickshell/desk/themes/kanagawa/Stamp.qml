import QtQuick

// One workspace, by its name. An empty one is faint, an occupied one is written in ink, and
// the one on display is carved in a red seal.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    implicitWidth: name.implicitWidth + 16
    implicitHeight: 26

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        radius: 3
        visible: root.shown
        color: root.focused ? Theme.seal : Theme.faded(Theme.seal, 0.6)
        border.width: 1
        border.color: Theme.sealDeep
    }

    // A workspace on display on another screen is underlined in red.
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 4
        width: name.implicitWidth
        height: 2
        visible: root.lit && !root.shown
        color: Theme.seal
    }

    Text {
        id: name
        anchors.centerIn: parent
        text: root.label
        font.family: Theme.labelFont
        font.pixelSize: 14
        font.weight: root.occupied || root.shown ? Font.Bold : Font.Normal
        font.italic: !root.occupied && !root.shown
        color: root.shown ? Theme.paper : root.urgent ? Theme.seal : root.occupied || root.lit ? Theme.ink : Theme.faded(Theme.textDim, 0.6)
        opacity: root.urgent ? pulse : 1

        property real pulse: 1
        SequentialAnimation on pulse {
            running: root.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 0.3; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        }
    }
}
