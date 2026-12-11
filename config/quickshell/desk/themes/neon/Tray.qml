import QtQuick
import qs.widgets

// The tray: application icons behind the dark glass of a small window.
Item {
    id: root

    required property var window

    visible: icons.count > 0
    implicitWidth: icons.implicitWidth + 16
    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        radius: 3
        color: Qt.rgba(0, 0, 0, 0.45)
        border.width: 1
        border.color: Theme.faded(Theme.metalLight, 0.5)
    }

    TrayIcons {
        id: icons
        anchors.centerIn: parent
        window: root.window
        spacing: 7
        iconSize: 16
    }
}
