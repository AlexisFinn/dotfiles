import QtQuick

// One workspace: a small sign that hangs from the cable, its name in tubes inside a tube frame.
// An empty one is grey glass; an occupied one shows its colour without light; the one on
// display has its frame lit, and its name too when it has the focus. An urgent one is all red.
// `shown`: displayed on this screen. `lit`: displayed on any screen. `focused`: has the focus.
Item {
    id: root

    property string label
    property bool shown: false
    property bool lit: false
    property bool focused: false
    property bool occupied: false
    property bool urgent: false

    readonly property bool glowing: (shown && focused) || urgent
    readonly property color tint: urgent ? Theme.alert : Theme.ember

    implicitWidth: name.implicitWidth + 22
    implicitHeight: Theme.panelHeight

    Hangers {
        anchors.fill: parent
        inset: 6
    }

    Casing {
        anchors.fill: parent
    }

    TubeFrame {
        anchors.fill: parent
        anchors.margins: 3.5
        radius: 3
        girth: 1.5
        visible: root.lit || root.urgent
        color: root.tint
        glass: Theme.low(root.tint)
        lit: root.shown || root.urgent ? 1 : 0
    }

    NeonText {
        id: name
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 1
        text: root.label
        color: root.tint
        glass: root.occupied || root.lit ? Theme.low(root.tint) : Theme.dead
        lit: root.glowing ? 1 : 0
        font.pixelSize: 13
    }
}
