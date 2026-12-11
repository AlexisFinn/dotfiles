import QtQuick

// A sheet of print paper: cream, shaded from the top like a sky printed in gradation, with an
// ink keyline `margin` inside its edge. It casts a short shadow, for which the sheet stands
// `pad` inside its item.
Item {
    id: root

    property int pad: 0
    property int margin: 5
    // How far down the sheet the shade of the sky reaches, from 0 to 1.
    property real sky: 0.4
    property color line: Theme.indigo

    Rectangle {
        x: root.pad + 2
        y: root.pad + 3
        width: sheet.width
        height: sheet.height
        radius: 3
        color: "black"
        opacity: 0.35
        visible: root.pad > 0
    }

    Rectangle {
        id: sheet
        anchors.fill: parent
        anchors.margins: root.pad
        radius: 2
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.paperShade }
            GradientStop { position: root.sky; color: Theme.paper }
            GradientStop { position: 1; color: Theme.paper }
        }

        Rectangle {
            anchors.fill: parent
            anchors.margins: root.margin
            color: "transparent"
            border.width: 1.5
            border.color: root.line
        }
    }
}
