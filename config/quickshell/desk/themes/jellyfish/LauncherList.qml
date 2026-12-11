import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// What the launcher has to show: the search field, where a jellyfish lights up once something is
// typed, what a menu has to say, the matches and the keys. The selected match lies on a lighter
// band over a stroke in the colours of the jellyfish.
Item {
    id: root

    property int rowHeight: 44

    // How tall the message of the menu is, with the gap above it; 0 without a message.
    readonly property real messageRoom: message.visible ? message.height + 8 : 0

    Rectangle {
        id: field
        width: parent.width
        height: 44
        color: Theme.hollow
        border.width: 1
        border.color: Theme.faded(Theme.cream, input.text === "" ? 0.35 : 0.8)

        Medusa {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 2
            stage: input.text === "" ? 1 : 3
            tones: input.text === "" ? Theme.creamTones : Theme.spectrum
            opacity: input.text === "" ? 0.7 : 1
        }

        Text {
            id: count
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            visible: Launcher.hasList
            text: Launcher.results.length + " / " + Launcher.rows.length
            font.family: Theme.valueFont
            font.pixelSize: 12
            color: Theme.textDim
        }

        SearchInput {
            id: input
            x: 42
            width: parent.width - x - 18 - (count.visible ? count.width + 12 : 0)
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.labelFont
            font.pixelSize: 16
            color: Theme.cream
            selectionColor: Theme.magenta
            selectedTextColor: Theme.cream
            cursorDelegate: Rectangle {
                width: 2
                color: Theme.green
            }
        }

        Text {
            x: input.x + 4
            width: input.width - 4
            anchors.verticalCenter: input.verticalCenter
            visible: input.text === ""
            elide: Text.ElideRight
            text: Launcher.menu ? Launcher.menu.placeholder : "Que cherches-tu ?"
            font.family: input.font.family
            font.pixelSize: input.font.pixelSize
            color: Theme.faded(Theme.textDim, 0.7)
        }
    }

    Text {
        id: message
        y: field.y + field.height + 10
        width: parent.width
        visible: text !== ""
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: Launcher.menu?.message ?? ""
        font.family: Theme.labelFont
        font.pixelSize: 14
        color: Theme.textDim
    }

    ListView {
        id: list
        y: (message.visible ? message.y + message.height : field.y + field.height) + 10
        width: parent.width
        // As tall as a whole number of rows.
        height: Math.floor((hint.y - 8 - y) / root.rowHeight) * root.rowHeight
        visible: Launcher.hasList
        clip: true
        model: Launcher.results
        currentIndex: Launcher.selected
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool isSelected: index === Launcher.selected
            readonly property bool isUrgent: modelData.isUrgent ?? false
            readonly property bool isActive: modelData.isActive ?? false
            readonly property bool hasIcon: modelData.icon !== ""
            readonly property real labelX: hasIcon ? 74 : 38

            width: list.width
            height: root.rowHeight

            Rectangle {
                y: 3
                width: parent.width
                height: parent.height - 6
                visible: row.isSelected
                color: Theme.faded(Theme.suitLight, 0.42)

                SpectrumBar {
                    y: parent.height - height
                    width: parent.width
                    height: 2
                }
            }

            // A jellyfish marks the selected row; a menu marks its own rows, in red for the
            // urgent ones and in green for the active ones.
            Medusa {
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 1
                visible: row.isSelected || row.isUrgent || row.isActive
                stage: row.isSelected || row.isUrgent ? 3 : 2
                tones: row.isUrgent ? Theme.alertTones : row.isActive ? Theme.doneTones : Theme.spectrum
            }

            IconImage {
                x: 38
                anchors.verticalCenter: parent.verticalCenter
                visible: row.hasIcon
                implicitSize: 26
                source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
            }

            Text {
                id: name
                x: row.labelX
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, (parent.width - row.labelX - 18) * (row.modelData.detail === "" ? 1 : 0.6))
                elide: Text.ElideRight
                text: row.modelData.label
                font.family: Theme.labelFont
                font.pixelSize: 15
                font.weight: row.isSelected ? Font.Bold : Font.Normal
                color: row.isUrgent ? Theme.alert : row.isActive ? Theme.done : row.isSelected ? Theme.cream : Theme.faded(Theme.cream, 0.85)
            }

            Text {
                anchors.left: name.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                text: row.modelData.detail
                font.family: Theme.labelFont
                font.pixelSize: 13
                color: row.isSelected ? Theme.faded(Theme.cream, 0.8) : Theme.faded(Theme.textDim, 0.8)
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    Launcher.selected = row.index;
                    Launcher.accept();
                }
            }
        }
    }

    Text {
        id: hint
        y: parent.height - height
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
        font.family: Theme.labelFont
        font.pixelSize: 11
        font.letterSpacing: 0.5
        color: Theme.faded(Theme.textDim, 0.75)
    }
}
