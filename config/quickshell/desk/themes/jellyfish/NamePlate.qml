import QtQuick

// A name tag of the suit: a dark housing as wide as its text, written in spaced capitals.
Casing {
    id: plate

    property alias text: label.text

    width: Math.max(200, Math.ceil(label.width) + 48)
    height: 28
    cut: 6
    hatches: 0
    tone: Theme.suitShade

    Text {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, 400)
        elide: Text.ElideRight
        font.family: Theme.labelFont
        font.pixelSize: 12
        font.weight: Font.DemiBold
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 3
        color: Theme.cream
    }
}
