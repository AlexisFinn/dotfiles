import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher

// One match of the launcher. The selected one stands beside a shining star, over a gold rule
// that dies out to the right. A menu marks its own rows with a ringed star, in red for the
// urgent ones and in green for the active ones.
Item {
    id: row

    required property var modelData
    required property int index

    readonly property bool isSelected: index === Launcher.selected
    readonly property bool isUrgent: modelData.isUrgent ?? false
    readonly property bool isActive: modelData.isActive ?? false
    readonly property bool hasIcon: modelData.icon !== ""
    readonly property real labelX: hasIcon ? 76 : 40
    readonly property color mark: isUrgent ? Theme.alert : isActive ? Theme.done : Theme.goldPale

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        visible: row.isSelected
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.faded(Theme.gold, 0.2) }
            GradientStop { position: 0.7; color: Theme.faded(Theme.gold, 0.05) }
            GradientStop { position: 1; color: Theme.faded(Theme.gold, 0) }
        }
    }

    Rectangle {
        x: 34
        y: parent.height - 3
        width: parent.width - x
        height: 1
        visible: row.isSelected
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.goldPale }
            GradientStop { position: 1; color: Theme.faded(Theme.gold, 0) }
        }
    }

    Rectangle {
        x: 17 - width / 2
        anchors.verticalCenter: parent.verticalCenter
        visible: !row.isSelected && (row.isUrgent || row.isActive)
        width: 20
        height: 20
        radius: 10
        color: "transparent"
        border.width: 1
        border.color: Theme.faded(row.mark, 0.8)
        antialiasing: true
    }

    Star {
        x: 17 - width / 2
        anchors.verticalCenter: parent.verticalCenter
        visible: row.isSelected || row.isUrgent || row.isActive
        width: row.isSelected ? 30 : 11
        bright: row.isSelected
        turn: 0.15
        tone: row.mark
    }

    IconImage {
        x: 40
        anchors.verticalCenter: parent.verticalCenter
        visible: row.hasIcon
        implicitSize: 26
        source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
    }

    Text {
        id: name
        x: row.labelX
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, (parent.width - row.labelX - 20) * (row.modelData.detail === "" ? 1 : 0.6))
        elide: Text.ElideRight
        text: row.modelData.label
        font.family: Theme.font
        font.pixelSize: 15
        font.weight: row.isSelected ? Font.DemiBold : Font.Normal
        color: row.isUrgent ? Theme.alert : row.isActive ? Theme.done : row.isSelected ? Theme.goldPale : Theme.faded(Theme.text, 0.88)
    }

    Text {
        anchors.left: name.right
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 20
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: row.modelData.detail
        font.family: Theme.font
        font.pixelSize: 12
        font.weight: Font.Light
        color: Theme.textDim
        opacity: row.isSelected ? 1 : 0.75
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            Launcher.selected = row.index;
            Launcher.accept();
        }
    }
}
