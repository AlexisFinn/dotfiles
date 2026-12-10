import QtQuick
import qs.services.osd

// The on-screen display as a plain pill: what is shown, a level and its figure.
Rectangle {
    implicitWidth: 340
    implicitHeight: 46
    radius: height / 2
    color: Plain.pane
    border.width: 1
    border.color: Plain.edge

    Text {
        id: name
        x: 20
        anchors.verticalCenter: parent.verticalCenter
        text: Osd.kind === "microphone" ? "Micro" : "Volume"
        font.family: Plain.font
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: Osd.muted ? Plain.alert : Plain.foreground
    }

    Rectangle {
        id: track
        anchors.left: name.right
        anchors.leftMargin: 14
        anchors.right: figure.left
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        height: 6
        radius: 3
        color: Plain.edge

        Rectangle {
            width: parent.width * Math.min(Osd.level, 1)
            height: parent.height
            radius: parent.radius
            color: Osd.muted ? Plain.dim : Plain.accent
        }
    }

    Text {
        id: figure
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        width: 46
        horizontalAlignment: Text.AlignRight
        text: Osd.muted ? "coupé" : Math.round(Osd.level * 100) + " %"
        font.family: Plain.font
        font.pixelSize: 13
        color: Osd.muted ? Plain.alert : Plain.dim
    }
}
