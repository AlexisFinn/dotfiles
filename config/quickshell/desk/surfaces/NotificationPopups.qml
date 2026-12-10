import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.services.notifications
import qs.themes

// The notifications on screen: a stack in the bottom right corner of each screen, the newest
// at the bottom. Each one is drawn by the chosen theme. A left click activates a notification,
// any other click dismisses it. The windows exist only while there is something to show.
Variants {
    model: Screens.all

    LazyLoader {
        id: loader

        required property var modelData
        active: Notifications.popups.length > 0

        PanelWindow {
            screen: loader.modelData

            anchors {
                bottom: true
                right: true
            }
            margins {
                bottom: 14
                right: 14
            }
            exclusiveZone: 0
            implicitWidth: Math.max(stack.implicitWidth, 1)
            implicitHeight: Math.max(stack.implicitHeight, 1)
            color: "transparent"
            WlrLayershell.namespace: "desk-notifications"
            WlrLayershell.layer: WlrLayer.Overlay

            Column {
                id: stack
                spacing: 10

                Repeater {
                    // No more than fit on a screen; the older ones wait for room.
                    model: Notifications.popups.slice(-5)

                    Loader {
                        id: card

                        required property var modelData
                        anchors.right: parent.right
                        sourceComponent: Themes.part("notification")
                        onLoaded: item.notification = modelData

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            onClicked: event => {
                                if (event.button === Qt.LeftButton)
                                    Notifications.activate(card.modelData);
                                else
                                    Notifications.dismiss(card.modelData);
                            }
                        }
                    }
                }
            }
        }
    }
}
