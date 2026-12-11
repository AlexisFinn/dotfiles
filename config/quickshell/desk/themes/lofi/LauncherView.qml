import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets
import "Lofi.js" as Lofi

// The launcher: a laptop under a string of lights, with the matches listed on its screen and
// the selected one on a band of dusk beside a lit bulb. The laptop opens as `shown` goes from 0
// to 1, and the string lights up with its screen.
Item {
    id: desk

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.35
    readonly property int rowHeight: 44
    readonly property int openDuration: 340
    readonly property int closeDuration: 200

    property real shown: 1

    // The room kept above the laptop for the string of lights.
    readonly property int headroom: 30

    width: laptop.width
    height: headroom + laptop.height

    Laptop {
        id: laptop
        y: desk.headroom
        lidWidth: Launcher.hasList ? 832 : 560
        opened: desk.shown

        Item {
            id: opening

            // What stands above the list, and how far down it starts: without a list, it sits
            // a little above the middle of the screen.
            readonly property real asked: header.height + 10 + field.height + (message.visible ? 10 + message.height : 0)
            readonly property real lead: Launcher.hasList ? 0 : Math.max(0, (hint.y - 8 - asked) * 0.4)

            anchors.fill: parent
            anchors.margins: 22
            anchors.bottomMargin: 12

            // What is asked, between two bulbs.
            Row {
                id: header
                anchors.horizontalCenter: parent.horizontalCenter
                y: opening.lead
                height: 24
                spacing: 4

                Bulb {
                    anchors.verticalCenter: parent.verticalCenter
                    stage: 2
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                    font.family: Theme.labelFont
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 2.5
                    color: Theme.dusk
                }

                Bulb {
                    anchors.verticalCenter: parent.verticalCenter
                    stage: 2
                }
            }

            // The search field: a hollow edged with dusk.
            Rectangle {
                id: field
                y: header.y + header.height + 10
                width: parent.width
                height: 44
                radius: 9
                color: Theme.faded(Theme.dusk, 0.06)
                border.width: 1
                border.color: Theme.faded(Theme.dusk, input.text === "" ? 0.3 : 0.6)

                Text {
                    id: count
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Launcher.hasList
                    text: Launcher.results.length + " / " + Launcher.rows.length
                    font.family: Theme.valueFont
                    font.pixelSize: 12
                    color: Theme.textDim
                    opacity: 0.7
                }

                SearchInput {
                    id: input
                    x: 22
                    width: parent.width - 44 - (count.visible ? count.width + 12 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 1
                    font.family: Theme.labelFont
                    font.pixelSize: 16
                    color: Theme.text
                    selectionColor: Theme.duskShade
                    selectedTextColor: Theme.text
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.glow
                    }
                }

                Text {
                    x: input.x + 6
                    width: input.width - 6
                    anchors.verticalCenter: input.verticalCenter
                    visible: input.text === ""
                    elide: Text.ElideRight
                    text: Launcher.menu ? Launcher.menu.placeholder : "Que cherches-tu ?"
                    font: input.font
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
                font.pixelSize: 13
                font.italic: true
                color: Theme.textDim
            }

            ListView {
                id: list
                y: (message.visible ? message.y + message.height : field.y + field.height) + 10
                width: parent.width
                height: hint.y - 8 - y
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
                    readonly property real labelX: hasIcon ? 78 : 42

                    width: list.width
                    height: desk.rowHeight

                    // The selected row lies on a band of dusk.
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 3
                        anchors.bottomMargin: 3
                        radius: 9
                        visible: row.isSelected
                        color: Theme.faded(Theme.dusk, 0.16)
                        border.width: 1
                        border.color: Theme.faded(Theme.dusk, 0.5)
                    }

                    // A lit bulb marks the selected row; a menu marks its own rows, a red
                    // bulb for the urgent ones and a green one for the finished ones.
                    Bulb {
                        x: 9
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.isSelected || row.isUrgent || row.isActive
                        stage: 2
                        halo: row.isSelected
                        tint: row.isUrgent ? Theme.alert : row.isActive ? Theme.done : Theme.glow
                        tintDeep: row.isUrgent ? Theme.alertDeep : row.isActive ? Qt.darker(Theme.done, 1.5) : Theme.glowDeep
                    }

                    IconImage {
                        x: 42
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.hasIcon
                        implicitSize: 26
                        source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
                    }

                    Text {
                        id: name
                        x: row.labelX
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: 1
                        width: Math.min(implicitWidth, (parent.width - row.labelX - 22) * (row.modelData.detail === "" ? 1 : 0.6))
                        elide: Text.ElideRight
                        text: row.modelData.label
                        font.family: Theme.labelFont
                        font.pixelSize: 15
                        font.weight: row.isSelected ? Font.Bold : Font.Medium
                        color: row.isUrgent ? Theme.alert : row.isSelected ? Theme.text : row.isActive ? Theme.done : Theme.faded(Theme.text, 0.82)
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
                        font.pixelSize: 13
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

    // A string of lights hung in swags over the top of the lid.
    Canvas {
        id: lights

        readonly property real inset: (parent.width - laptop.lidWidth) / 2 + 4

        width: parent.width
        height: desk.headroom + 14
        opacity: laptop.lit

        onWidthChanged: requestPaint()
        onInsetChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                lights.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Lofi.swags(ctx, inset, width - inset, 12, {
                span: 150,
                sag: 10,
                radius: 5,
                wire: Theme.wire,
                pin: Theme.dusk,
                color: Theme.glow,
                deep: Theme.glowDeep
            });
        }
    }
}
