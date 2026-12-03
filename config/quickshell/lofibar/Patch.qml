import QtQuick

// One workspace: its name beside its bulb. An empty one is a bare socket, an occupied one an
// unlit bead, and the one on display is lit.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    implicitWidth: content.implicitWidth + 12
    implicitHeight: 26

    Rectangle {
        anchors.fill: parent
        radius: 7
        visible: root.shown
        color: Theme.faded(Theme.dusk, root.focused ? 0.16 : 0.07)
        border.width: 1
        border.color: Theme.faded(Theme.dusk, root.focused ? 0.5 : 0.25)
    }

    Row {
        id: content
        anchors.centerIn: parent
        // The bulb's canvas leaves room for its halo, which may spill under the name.
        spacing: -4

        Bulb {
            anchors.verticalCenter: parent.verticalCenter
            stage: root.urgent || root.lit ? 2 : root.occupied ? 1 : 0
            halo: root.focused || root.urgent
            tint: root.urgent ? Theme.alert : Theme.glow
            tintDeep: root.urgent ? Theme.alertDeep : Theme.glowDeep
            opacity: root.urgent ? pulse : root.shown || !root.lit ? 1 : 0.6

            property real pulse: 1
            SequentialAnimation on pulse {
                running: root.urgent
                loops: Animation.Infinite
                NumberAnimation { to: 0.3; duration: 700; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            rightPadding: 6
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: root.shown ? Font.Bold : Font.Medium
            color: root.urgent ? Theme.alert : root.focused ? Theme.text : root.shown ? Theme.dusk : root.occupied ? Theme.textDim : Theme.faded(Theme.textDim, 0.55)
        }
    }
}
