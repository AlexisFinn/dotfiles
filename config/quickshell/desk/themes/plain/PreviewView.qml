import QtQuick
import qs.services.launcher

// The image of the selected launcher row in a plain frame.
Rectangle {
    implicitWidth: 420 + 2 * (border.width + 8)
    implicitHeight: 236 + 2 * (border.width + 8)
    radius: 8
    color: Plain.pane
    border.width: 1
    border.color: Plain.edge

    Image {
        anchors.fill: parent
        anchors.margins: parent.border.width + 8
        source: Launcher.preview !== "" ? "file://" + Launcher.preview : ""
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectCrop
        // A cropped image overflows its item.
        clip: true
        sourceSize: Qt.size(width, height)
    }
}
