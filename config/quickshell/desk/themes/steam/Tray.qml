import QtQuick
import qs.widgets

// The tray: application icons in a recessed well.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 12
    implicitHeight: 23

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: Qt.rgba(0, 0, 0, 0.45)
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.7)
    }

    Rectangle {
        x: 1
        y: parent.height - 1
        width: parent.width - 2
        height: 1
        color: Qt.rgba(1, 1, 1, 0.08)
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
