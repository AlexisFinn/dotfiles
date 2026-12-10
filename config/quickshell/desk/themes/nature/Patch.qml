import QtQuick
import QtQuick.Effects

// One workspace: its name beside what grows there. An empty one is a bud, an occupied one bears
// leaves, and the one on display is in bloom.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    implicitWidth: content.implicitWidth + 16
    implicitHeight: 26

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        visible: root.shown
        color: Theme.faded(Theme.petal, root.focused ? 0.2 : 0.09)
        border.width: 1
        border.color: Theme.faded(Theme.petal, root.focused ? 0.6 : 0.3)
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 4

        Sprout {
            id: sprout
            anchors.verticalCenter: parent.verticalCenter
            stage: root.urgent || root.lit ? 2 : root.occupied ? 1 : 0
            tint: root.urgent ? Theme.alert : Theme.petal
            tintDeep: root.urgent ? Theme.alertDeep : Theme.petalDeep
            level: root.urgent ? pulse : root.shown ? 1 : 0.6

            property real pulse: 1
            SequentialAnimation on pulse {
                running: root.urgent
                loops: Animation.Infinite
                NumberAnimation { to: 0.3; duration: 700; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
            }

            layer.enabled: root.focused
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: Theme.petal
                shadowBlur: 0.8
                shadowOpacity: 0.9
                shadowHorizontalOffset: 0
                shadowVerticalOffset: 0
                autoPaddingEnabled: true
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: root.shown ? Font.Bold : Font.Medium
            color: root.urgent ? Theme.alert : root.focused ? Theme.text : root.shown ? Theme.petal : root.occupied ? Theme.textDim : Theme.faded(Theme.textDim, 0.55)
        }
    }
}
