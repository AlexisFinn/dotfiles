import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// What stands in the open mouth of the launcher: the search field on a plate edged in
// turquoise, what a menu has to say, the matches with the chosen one held by a red blade, and
// the keys.
Item {
    id: maw

    property int rowHeight: 44

    // How tall the message of the menu is, with the gap above it; 0 without a message.
    readonly property real messageRoom: message.visible ? message.height + 10 : 0

    Plate {
        id: field
        width: parent.width
        height: 44
        cut: 8
        seed: 5
        family: "teal"
        edge: Theme.teal

        Text {
            id: count
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: parent.verticalCenter
            visible: Launcher.hasList
            text: Launcher.results.length + " / " + Launcher.rows.length
            font.family: Theme.textFont
            font.pixelSize: 12
            color: Theme.textDim
        }

        SearchInput {
            id: input
            x: 24
            width: parent.width - 48 - (count.visible ? count.width + 12 : 0)
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.textFont
            font.pixelSize: 16
            color: Theme.bone
            selectionColor: Theme.tealMid
            selectedTextColor: Theme.bone
            cursorDelegate: Rectangle {
                width: 2
                color: Theme.eye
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
            color: Theme.textDim
            opacity: 0.7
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
        font.family: Theme.textFont
        font.pixelSize: 14
        color: Theme.textDim
    }

    ListView {
        id: list
        y: field.y + field.height + maw.messageRoom + 10
        width: parent.width
        // As tall as a whole number of rows.
        height: Math.floor((hint.y - 8 - y) / maw.rowHeight) * maw.rowHeight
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
            readonly property bool marked: (isUrgent || isActive) && !hasIcon
            readonly property real labelX: hasIcon ? 66 : marked ? 50 : 30

            width: list.width
            height: maw.rowHeight

            // A menu marks its own rows: the blade of an active one is turquoise, and an urgent
            // one keeps a red stone.
            Loader {
                anchors.fill: parent
                anchors.topMargin: 2
                anchors.bottomMargin: 2
                active: row.isSelected
                sourceComponent: Blade {
                    family: row.isActive && !row.isUrgent ? "lit" : "red"
                }
            }

            Loader {
                x: 28
                anchors.verticalCenter: parent.verticalCenter
                active: row.marked
                sourceComponent: Shard {
                    family: row.isUrgent ? (row.isSelected ? "bone" : "red") : row.isSelected ? "bone" : "teal"
                }
            }

            IconImage {
                x: 30
                anchors.verticalCenter: parent.verticalCenter
                visible: row.hasIcon
                implicitSize: 26
                source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
            }

            Text {
                id: name
                x: row.labelX
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, (parent.width - row.labelX - 30) * (row.modelData.detail === "" ? 1 : 0.6))
                elide: Text.ElideRight
                text: row.modelData.label
                font.family: Theme.textFont
                font.pixelSize: 15
                font.weight: row.isSelected ? Font.Bold : Font.Medium
                color: row.isSelected ? (row.isActive && !row.isUrgent ? Theme.petrolDeep : Theme.bone) : row.isUrgent ? Theme.salmon : row.isActive ? Theme.eye : Theme.text
            }

            Text {
                anchors.left: name.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 30
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                text: row.modelData.detail
                font.family: Theme.textFont
                font.pixelSize: 13
                color: row.isSelected ? (row.isActive && !row.isUrgent ? Theme.petrol : Theme.bone) : Theme.textDim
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
        font.family: Theme.textFont
        font.pixelSize: 11
        font.letterSpacing: 0.5
        color: Theme.textDim
        opacity: 0.8
    }
}
