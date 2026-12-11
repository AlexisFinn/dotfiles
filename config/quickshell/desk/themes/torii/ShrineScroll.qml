import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets
import "Torii.js" as Torii

// The scroll that hangs between the posts of the launcher gate: the search field, what a menu has
// to say, the matches with the selected one on a stroke of crimson ink, and the keys. It unrolls
// downwards from its top edge behind a wooden rod as `unrolled` goes from 0 to 1, and what is
// written on it stays where it is.
Item {
    id: scroll

    property real unrolled: 1
    property int rowHeight: 44

    // How much of the top and of the bottom of the scroll is hidden, by the beam it hangs from
    // and by the snow it reaches into.
    property int headroom: 0
    property int footroom: 0

    // How tall the message of the menu is, with the gap above it; 0 without a message.
    readonly property real messageRoom: message.visible ? message.height + 8 : 0

    Item {
        id: sheet
        width: parent.width
        height: parent.height * scroll.unrolled
        clip: true

        Rectangle {
            width: scroll.width
            height: scroll.height
            color: Theme.pane
        }

        Item {
            id: opening
            x: 26
            y: scroll.headroom
            width: scroll.width - 2 * x
            height: scroll.height - scroll.headroom - scroll.footroom

            // The search field: a hollow edged with ice.
            Rectangle {
                id: field
                width: parent.width
                height: 44
                radius: 4
                color: Theme.faded(Theme.ice, 0.06)
                border.width: 1
                border.color: Theme.faded(Theme.ice, input.text === "" ? 0.3 : 0.6)

                Text {
                    id: count
                    anchors.right: parent.right
                    anchors.rightMargin: 18
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Launcher.hasList
                    text: Launcher.results.length + " / " + Launcher.rows.length
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    color: Theme.textDim
                    opacity: 0.7
                }

                SearchInput {
                    id: input
                    x: 20
                    width: parent.width - 40 - (count.visible ? count.width + 12 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.labelFont
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.crimsonDeep
                    selectedTextColor: Theme.snow
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.crimson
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
                    font.italic: true
                    color: Theme.textDim
                    opacity: 0.55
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
                font.family: Theme.valueFont
                font.pixelSize: 14
                font.italic: true
                color: Theme.textDim
            }

            ListView {
                id: list
                y: (message.visible ? message.y + message.height : field.y + field.height) + 10
                width: parent.width
                // As tall as a whole number of rows.
                height: Math.floor((hint.y - 8 - y) / scroll.rowHeight) * scroll.rowHeight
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
                    height: scroll.rowHeight

                    // The selected row lies on a stroke of crimson ink.
                    Canvas {
                        anchors.fill: parent
                        visible: row.isSelected
                        opacity: 0.9
                        onVisibleChanged: requestPaint()
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.reset();
                            Torii.brush(ctx, 0, 6, width, height - 12, Theme.crimsonDeep, 3);
                        }
                    }

                    // Blossom marks the selected row; a menu marks its own rows, in red
                    // for the urgent ones and in green for the finished ones.
                    Blossom {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.isSelected || row.isUrgent || row.isActive
                        stage: row.isSelected ? 2 : 1
                        seed: 4
                        tones: row.isUrgent ? ({
                                    deep: Theme.alertDeep,
                                    mid: Theme.alert,
                                    pale: Qt.lighter(Theme.alert, 1.3)
                                }) : row.isActive ? ({
                                    deep: Qt.darker(Theme.done, 1.7),
                                    mid: Theme.done,
                                    pale: Qt.lighter(Theme.done, 1.3)
                                }) : ({
                                    deep: Theme.blush,
                                    mid: Theme.snow,
                                    pale: Theme.snow
                                })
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
                        width: Math.min(implicitWidth, (parent.width - row.labelX - 22) * (row.modelData.detail === "" ? 1 : 0.6))
                        elide: Text.ElideRight
                        text: row.modelData.label
                        font.family: Theme.labelFont
                        font.pixelSize: 15
                        font.weight: row.isSelected ? Font.Bold : Font.Normal
                        color: row.isSelected ? Theme.snow : row.isUrgent ? Theme.alert : row.isActive ? Theme.done : Theme.faded(Theme.text, 0.85)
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
                        font.family: Theme.valueFont
                        font.pixelSize: 14
                        font.italic: true
                        color: Theme.textDim
                        opacity: row.isSelected ? 1 : 0.65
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
                color: Theme.textDim
                opacity: 0.6
            }
        }
    }

    // The rod that weighs the scroll down, with a red knob at each end.
    Rectangle {
        id: rod
        x: -8
        y: sheet.height - height / 2
        width: parent.width + 16
        height: 8
        radius: 4
        visible: scroll.unrolled > 0 && scroll.unrolled < 1
        color: Theme.timber
        border.width: 1
        border.color: Theme.timberLight

        Repeater {
            model: 2

            Rectangle {
                required property int index
                x: index === 0 ? -3 : rod.width - width + 3
                y: -1
                width: 7
                height: 10
                radius: 2
                color: Theme.crimsonDeep
            }
        }
    }
}
