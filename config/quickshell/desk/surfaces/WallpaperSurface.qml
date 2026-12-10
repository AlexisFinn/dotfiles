import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// The wallpaper named by the colour scheme, behind everything on each screen, cropped to fill
// it. A new one fades in over the old one.
Variants {
    model: Screens.all

    PanelWindow {
        id: window

        required property var modelData
        screen: modelData

        readonly property string wanted: Scheme.colors.wallpaper ?? ""

        // The picture under the one fading in.
        property string settled: ""

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "black"
        WlrLayershell.namespace: "desk-wallpaper"
        WlrLayershell.layer: WlrLayer.Background

        // Nothing moves once a picture is up: the window is drawn again only while one comes.
        updatesEnabled: incoming.status === Image.Loading || fade.running || settling.running

        Image {
            anchors.fill: parent
            source: window.settled
            sourceSize: Qt.size(window.width * window.devicePixelRatio, window.height * window.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
        }

        Image {
            id: incoming
            anchors.fill: parent
            source: window.wanted
            sourceSize: Qt.size(window.width * window.devicePixelRatio, window.height * window.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: 0
            onStatusChanged: {
                if (status === Image.Ready)
                    fade.restart();
            }
        }

        NumberAnimation {
            id: fade
            target: incoming
            property: "opacity"
            from: 0
            to: 1
            duration: 500
            onFinished: {
                window.settled = window.wanted;
                settling.restart();
            }
        }

        // Leaves the last frames the time to reach the screen.
        Timer {
            id: settling
            interval: 300
        }
    }
}
