import QtQuick

// One workspace: its name beside what its twig bears. An empty one is bare, an occupied one in
// bud, and the one on display in blossom; the one that has the focus is stamped with a crimson
// seal.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    readonly property bool sealed: (shown && focused) || urgent
    readonly property color ink: urgent ? Theme.alertDeep : Theme.crimsonDeep

    implicitWidth: content.implicitWidth + 10
    implicitHeight: 24

    // The seal: a block of crimson with a hairline cut just inside its edge. A workspace
    // displayed without the focus only bears its outline.
    Rectangle {
        anchors.fill: parent
        radius: 3
        visible: root.shown || root.urgent
        color: root.sealed ? root.ink : Theme.faded(Theme.crimson, 0.1)
        border.width: 1
        border.color: root.sealed ? Theme.faded(Theme.blush, 0.55) : Theme.faded(Theme.crimson, 0.6)
        opacity: root.urgent ? pulse : 1

        property real pulse: 1
        SequentialAnimation on pulse {
            running: root.urgent
            loops: Animation.Infinite
            NumberAnimation { to: 0.35; duration: 700; easing.type: Easing.InOutSine }
            NumberAnimation { to: 1; duration: 700; easing.type: Easing.InOutSine }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2.5
            radius: 1.5
            visible: root.sealed
            color: "transparent"
            border.width: 1
            border.color: Theme.faded(Theme.blush, 0.3)
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 1

        Blossom {
            anchors.verticalCenter: parent.verticalCenter
            stage: root.lit || root.urgent ? 2 : root.occupied ? 1 : 0
            seed: root.label.length * 3 + 1
            // On the seal the blossom is all in pale tones.
            tones: root.sealed ? ({
                        deep: Theme.blush,
                        mid: Theme.snow,
                        pale: Theme.snow
                    }) : Theme.blossom
            opacity: root.shown || !root.lit ? 1 : 0.6
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            rightPadding: 5
            text: root.label
            font.family: Theme.labelFont
            font.pixelSize: 13
            font.weight: root.shown ? Font.Bold : Font.Medium
            color: root.sealed ? Theme.snow : root.shown ? Theme.blush : root.occupied ? Theme.text : Theme.faded(Theme.textDim, 0.6)
        }
    }
}
