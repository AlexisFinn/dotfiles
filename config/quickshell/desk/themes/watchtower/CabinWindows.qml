import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// The windows of the launcher cabin: the search field, what a menu has to say, and one window
// for each match, the selected one fully lit. The windows are dark panes until the lamps go on:
// the field as `fieldLit` goes from 0 to 1, then the rows one after the other from the top as
// `rowsLit` does.
Item {
    id: cabin

    property real fieldLit: 1
    property real rowsLit: 1
    property int rowHeight: 44

    // How tall the message of the menu is, with the gap above it; 0 without a message.
    readonly property real messageRoom: message.visible ? message.height + 10 : 0

    // The search field: a window whose frame lights up.
    Rectangle {
        id: field
        width: parent.width
        height: 44
        radius: 2
        color: Theme.night
        border.width: 2
        border.color: Theme.glass

        Rectangle {
            anchors.fill: parent
            radius: 2
            opacity: cabin.fieldLit
            color: Theme.lamplit
            border.width: 2
            border.color: input.text === "" ? Theme.glowDeep : Theme.glow
        }

        Item {
            anchors.fill: parent
            opacity: cabin.fieldLit

            Text {
                id: count
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                visible: Launcher.hasList
                text: Launcher.results.length + " / " + Launcher.rows.length
                font.family: Theme.valueFont
                font.pixelSize: 12
                font.weight: Font.DemiBold
                color: Theme.textDim
            }

            SearchInput {
                id: input
                x: 18
                width: parent.width - 36 - (count.visible ? count.width + 12 : 0)
                anchors.verticalCenter: parent.verticalCenter
                font.family: Theme.labelFont
                font.pixelSize: 16
                font.weight: Font.Medium
                color: Theme.glowPale
                selectionColor: Theme.glow
                selectedTextColor: Theme.night
                cursorDelegate: Rectangle {
                    width: 2
                    color: Theme.glow
                }
            }

            Text {
                x: input.x + 4
                width: input.width - 4
                anchors.verticalCenter: input.verticalCenter
                visible: input.text === ""
                elide: Text.ElideRight
                text: Launcher.menu ? Launcher.menu.placeholder : "Que guettes-tu ?"
                font.family: input.font.family
                font.pixelSize: input.font.pixelSize
                color: Theme.faded(Theme.textDim, 0.75)
            }
        }
    }

    Text {
        id: message
        y: field.y + field.height + 10
        width: parent.width
        visible: text !== ""
        opacity: cabin.fieldLit
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: Launcher.menu?.message ?? ""
        font.family: Theme.labelFont
        font.pixelSize: 13
        color: Theme.textDim
    }

    ListView {
        id: list
        y: field.y + field.height + 10 + cabin.messageRoom
        width: parent.width
        // As tall as a whole number of rows.
        height: Math.floor((parent.height - y) / cabin.rowHeight) * cabin.rowHeight
        visible: Launcher.hasList
        clip: true
        model: Launcher.results
        currentIndex: Launcher.selected
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds

        readonly property int firstRow: Math.floor(contentY / cabin.rowHeight)
        readonly property int rowsInView: height / cabin.rowHeight

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool isSelected: index === Launcher.selected
            readonly property bool isUrgent: modelData.isUrgent ?? false
            readonly property bool isActive: modelData.isActive ?? false
            readonly property bool hasIcon: modelData.icon !== ""
            readonly property real labelX: hasIcon ? 62 : 30
            // The lamps go on from the top of the list down.
            readonly property real lit: Math.max(0, Math.min(1, cabin.rowsLit * (list.rowsInView + 2) - (index - list.firstRow)))
            readonly property color mark: isUrgent ? Theme.ember : isActive ? Theme.done : Theme.glow

            width: list.width
            height: cabin.rowHeight

            Rectangle {
                id: pane
                y: 2
                width: parent.width
                height: parent.height - 4
                radius: 2
                color: Theme.night

                Rectangle {
                    anchors.fill: parent
                    radius: 2
                    opacity: row.lit
                    color: row.isSelected ? Theme.glow : Theme.lamplit
                }
            }

            Item {
                anchors.fill: pane
                opacity: row.lit

                // A menu marks its own rows with a lamp, red for the urgent ones and green
                // for the finished ones; on the selected row the lamp keeps a dark rim.
                Rectangle {
                    x: 11
                    anchors.verticalCenter: parent.verticalCenter
                    visible: row.isUrgent || row.isActive
                    width: 9
                    height: 9
                    radius: 1
                    color: row.mark
                    border.width: row.isSelected ? 1.5 : 0
                    border.color: Theme.night
                }

                IconImage {
                    x: 26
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
                    font.pixelSize: 14
                    font.weight: row.isSelected ? Font.Bold : Font.Medium
                    color: row.isSelected ? Theme.night : row.isUrgent ? Theme.ember : row.isActive ? Theme.done : Theme.text
                }

                Text {
                    anchors.left: name.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    text: row.modelData.detail
                    font.family: Theme.labelFont
                    font.pixelSize: 12
                    color: row.isSelected ? Theme.faded(Theme.night, 0.8) : Theme.textDim
                }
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
}
