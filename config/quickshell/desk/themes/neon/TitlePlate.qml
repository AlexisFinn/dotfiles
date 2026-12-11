import QtQuick

// The title of a sign: amber tubes in a plate of green metal, as wide as its word. `lit` is
// the current in the tubes.
Casing {
    id: plate

    property string text
    property real lit: 1
    property real maxWidth: 420

    implicitWidth: Math.max(200, word.width + 56)
    implicitHeight: 42
    tone: Theme.verdigris
    edge: Theme.verdigrisLight

    NeonText {
        id: word
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 1
        width: Math.min(implicitWidth, plate.maxWidth)
        text: plate.text
        color: Theme.amber
        lit: plate.lit
        font.pixelSize: 16
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 4
    }
}
