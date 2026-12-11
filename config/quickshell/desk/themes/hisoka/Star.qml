import QtQuick

// The star painted on the magician's cheek.
Text {
    property int size: 16

    text: "★"
    font.family: Theme.suitFont
    font.pixelSize: size
    color: Theme.star
}
