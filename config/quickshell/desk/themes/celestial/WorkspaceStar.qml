import QtQuick

// One workspace as a star of the constellation, with its name under it. An empty one is a mere
// point and an occupied one a star; the one on display bears a ring, and the one that has the
// focus shines. An urgent one shines in red and throbs.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false
    // How far below the line of the stars this one stands.
    property real rise: 0
    property real turn: 0

    readonly property bool leading: shown && focused
    readonly property bool shining: leading || urgent
    readonly property bool point: !occupied && !lit && !urgent

    // Where the star stands, and how far from it a line of the constellation stops.
    readonly property real starX: width / 2
    readonly property real starY: 11 + rise
    readonly property real clearance: point ? 4 : shining ? 9 : lit ? 11 : 8

    implicitWidth: Math.max(name.implicitWidth, 16) + 12
    implicitHeight: Theme.panelHeight

    Item {
        x: root.starX
        y: root.starY
        opacity: root.urgent ? pulse : root.lit && !root.shown ? 0.55 : 1

        property real pulse: 1
        SequentialAnimation on pulse {
            running: root.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 0.35; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        }

        Rectangle {
            anchors.centerIn: parent
            visible: root.point
            width: 3
            height: 3
            radius: 1.5
            color: Theme.faded(Theme.gold, 0.7)
        }

        Rectangle {
            anchors.centerIn: parent
            visible: root.lit && !root.shining
            width: 19
            height: 19
            radius: 9.5
            color: "transparent"
            border.width: 1
            border.color: Theme.faded(Theme.gold, 0.8)
            antialiasing: true
        }

        Star {
            anchors.centerIn: parent
            visible: !root.point
            width: root.shining ? 24 : 11
            turn: root.turn
            bright: root.shining
            tone: root.urgent ? Theme.alert : root.leading ? Theme.goldPale : Theme.gold
        }
    }

    Text {
        id: name
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        text: root.label
        font.family: Theme.font
        font.pixelSize: 11
        font.weight: root.shown ? Font.DemiBold : Font.Normal
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1
        color: root.urgent ? Theme.alert : root.leading ? Theme.goldPale : root.shown ? Theme.gold : root.occupied ? Theme.text : Theme.faded(Theme.textDim, 0.7)
    }
}
