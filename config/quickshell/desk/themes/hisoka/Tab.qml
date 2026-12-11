import QtQuick

// One workspace as a small card bearing its name, dealt the suit `suit`. An empty one lies
// face down, an occupied one face up, and the one on display is held up by a strand of gum.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property int suit: 0
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    readonly property bool faceUp: occupied || lit || urgent

    implicitWidth: content.implicitWidth + 14
    implicitHeight: 28

    Rectangle {
        id: face
        y: root.shown ? 1 : 3
        width: parent.width
        height: 22
        radius: 4
        color: root.faceUp ? Theme.card : Theme.back
        border.width: 1
        border.color: root.urgent ? Theme.red : root.faceUp ? Theme.cardShade : Theme.backLight
        opacity: root.shown || !root.faceUp ? 1 : 0.78

        Row {
            id: content
            anchors.centerIn: parent
            spacing: 3

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.faceUp
                text: Theme.suit(root.suit)
                font.family: Theme.suitFont
                font.pixelSize: 12
                color: Theme.suitColor(root.suit)
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                font.family: Theme.labelFont
                font.pixelSize: 12
                font.weight: root.shown ? Font.Bold : Font.DemiBold
                color: root.urgent ? Theme.red : root.faceUp ? Theme.ink : Theme.faded(Theme.gumLight, 0.75)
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
    }

    Gum {
        x: 3
        y: parent.height - height
        width: parent.width - 6
        height: 4
        visible: root.shown
        opacity: root.focused ? 1 : 0.5
    }
}
