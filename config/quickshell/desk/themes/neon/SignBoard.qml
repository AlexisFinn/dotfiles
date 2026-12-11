import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// What is written on the launcher sign under its title: the search field in a frame of cyan
// tube, what a menu has to say, the matches with the selected one in a frame of orange tube,
// and the keys. `fieldLit` and `lit` are the current in the tubes of the field and of the
// list; the rows can be read without it.
Item {
    id: board

    property real fieldLit: 1
    property real lit: 1
    property int rowHeight: 44

    // How tall the message of the menu is, with the gap above it; 0 without a message.
    readonly property real messageRoom: message.visible ? message.height + 10 : 0

    Rectangle {
        id: field
        width: parent.width
        height: 44
        radius: 5
        color: Qt.rgba(0, 0, 0, 0.5)

        TubeFrame {
            anchors.fill: parent
            radius: 5
            girth: 1.5
            color: Theme.cyan
            lit: board.fieldLit
        }

        Text {
            id: count
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            visible: Launcher.hasList
            text: Launcher.results.length + " / " + Launcher.rows.length
            font.family: Theme.textFont
            font.pixelSize: 12
            color: Theme.textDim
        }

        SearchInput {
            id: input
            x: 18
            width: parent.width - 36 - (count.visible ? count.width + 12 : 0)
            anchors.verticalCenter: parent.verticalCenter
            font.family: Theme.textFont
            font.pixelSize: 16
            color: Theme.text
            selectionColor: Theme.low(Theme.cyan)
            selectedTextColor: Theme.text
            cursorDelegate: Rectangle {
                width: 2
                radius: 1
                color: Theme.cyan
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
            opacity: 0.6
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
        y: field.y + field.height + board.messageRoom + 10
        width: parent.width
        // As tall as a whole number of rows.
        height: Math.floor((hint.y - 8 - y) / board.rowHeight) * board.rowHeight
        visible: Launcher.hasList
        opacity: 0.4 + 0.6 * board.lit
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
            readonly property real labelX: hasIcon ? 62 : 26
            // A menu marks its own rows: red tube for the urgent ones, cyan for the active ones.
            readonly property color tint: isUrgent ? Theme.alert : isActive ? Theme.cyan : Theme.ember

            width: list.width
            height: board.rowHeight

            Loader {
                anchors.fill: parent
                anchors.margins: 7
                anchors.topMargin: 4
                anchors.bottomMargin: 4
                active: row.isSelected
                sourceComponent: TubeFrame {
                    radius: 6
                    color: row.tint
                    lit: board.lit
                }
            }

            Tube {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                height: 16
                visible: (row.isUrgent || row.isActive) && !row.hasIcon
                color: row.tint
            }

            IconImage {
                x: 24
                anchors.verticalCenter: parent.verticalCenter
                visible: row.hasIcon
                implicitSize: 26
                source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
            }

            Text {
                id: name
                x: row.labelX
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, (parent.width - row.labelX - 22) * (row.modelData.detail === "" ? 1 : 0.6))
                elide: Text.ElideRight
                text: row.modelData.label
                font.family: Theme.textFont
                font.pixelSize: 15
                font.weight: row.isSelected ? Font.Bold : Font.Medium
                color: row.isUrgent ? Qt.lighter(Theme.alert, 1.35) : row.isActive ? Qt.lighter(Theme.cyan, 1.2) : row.isSelected ? Theme.hot(Theme.amber) : Theme.text
            }

            Text {
                anchors.left: name.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                text: row.modelData.detail
                font.family: Theme.textFont
                font.pixelSize: 13
                color: Theme.textDim
                opacity: row.isSelected ? 1 : 0.75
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
        opacity: 0.7
    }
}
