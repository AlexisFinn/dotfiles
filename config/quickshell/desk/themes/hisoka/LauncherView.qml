import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// The launcher: the ace of spades at the front of a hand of cards. Its face bears what is
// asked and the matches, each beside a suit and the selected one on a strand of gum.
//
// `shown` goes from 0, the card seen from its back, to 1: the card turns over about its
// upright axis, then the hand fans out behind it.
Item {
    id: table

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.45
    readonly property int rowHeight: 48
    readonly property int openDuration: 440
    readonly property int closeDuration: 240

    property real shown: 1

    readonly property int cardWidth: 600
    // Where what is asked ends, down the face of the ace.
    readonly property real asked: message.visible ? message.y + message.height : field.y + field.height
    readonly property real cardHeight: Launcher.hasList ? 800 : asked + 16 + hint.height + 40

    // The cards of the hand turn about a point this far below the top of the ace.
    readonly property real pivot: cardHeight + 220
    readonly property var fan: [
        { angle: -14, rank: "K", suit: 1 },
        { angle: 14, rank: "10", suit: 0 },
        { angle: -7, rank: "Q", suit: 3 },
        { angle: 7, rank: "J", suit: 2 }
    ]
    // The room the fanned cards take on each side of the ace, above it and below it.
    readonly property real reach: Math.sin(14 * Math.PI / 180) * pivot + 24
    readonly property int headroom: 44
    readonly property int footroom: 80

    // How far the ace is turned from its face, in degrees.
    readonly property real turn: (1 - grown(0, 0.62)) * 180
    readonly property real spread: sprung(0.42, 1)

    width: cardWidth + 2 * reach
    height: cardHeight + headroom + footroom

    // How far a part of the hand has come, when it moves while `shown` goes from `from` to
    // `to`.
    function grown(from: real, to: real): real {
        return Math.max(0, Math.min(1, (shown - from) / (to - from)));
    }

    // The same, for what arrives with a little spring.
    function sprung(from: real, to: real): real {
        const rest = grown(from, to) - 1;
        return 1 + 2.7 * rest * rest * rest + 1.7 * rest * rest;
    }

    Item {
        id: hand
        anchors.fill: parent

        // The hand is one picture while it turns.
        layer.enabled: table.shown > 0 && table.shown < 1
        layer.smooth: true

        transform: [
            Scale {
                origin.x: hand.width / 2
                origin.y: hand.height / 2
                xScale: 0.8 + 0.2 * table.grown(0, 0.62)
                yScale: xScale
            },
            Rotation {
                origin.x: hand.width / 2
                origin.y: hand.height / 2
                axis.x: 0
                axis.y: 1
                axis.z: 0
                angle: table.turn
            }
        ]

        Repeater {
            model: table.fan

            Card {
                id: fanned
                required property var modelData

                x: table.reach
                y: table.headroom
                width: table.cardWidth
                height: table.cardHeight
                visible: table.turn < 90 && table.spread > 0
                rank: modelData.rank
                suit: modelData.suit
                quad: true
                indexSize: 30
                radius: 18

                transform: Rotation {
                    origin.x: fanned.width / 2
                    origin.y: table.pivot
                    angle: fanned.modelData.angle * table.spread
                }
            }
        }

        CardBack {
            x: table.reach
            y: table.headroom
            width: table.cardWidth
            height: table.cardHeight
            radius: 18
            visible: table.turn >= 90
        }

        Card {
            id: ace
            x: table.reach
            y: table.headroom
            width: table.cardWidth
            height: table.cardHeight
            visible: table.turn < 90
            indexSize: 30
            radius: 18
            lift: 6

            Item {
                id: content
                x: 40
                width: parent.width - 2 * x
                height: parent.height

                // What is asked, between the star and the tear.
                Row {
                    id: header
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 30
                    height: 30
                    spacing: 12

                    Star {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 20
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                        font.family: Theme.labelFont
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        font.letterSpacing: 3
                        font.capitalization: Font.AllUppercase
                        color: Theme.ink
                    }

                    Tear {
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // The search field: a slot edged with ink, which turns pink once something
                // is typed.
                Rectangle {
                    id: field
                    y: header.y + header.height + 22
                    width: parent.width
                    height: 46
                    radius: height / 2
                    color: Theme.faded(Theme.cardShade, 0.35)
                    border.width: 1.5
                    border.color: input.text === "" ? Theme.faded(Theme.ink, 0.35) : Theme.gumDeep

                    Text {
                        id: count
                        anchors.right: parent.right
                        anchors.rightMargin: 22
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Launcher.hasList
                        text: Launcher.results.length + " / " + Launcher.rows.length
                        font.family: Theme.valueFont
                        font.pixelSize: 13
                        font.italic: true
                        color: Theme.inkDim
                    }

                    SearchInput {
                        id: input
                        x: 24
                        width: parent.width - 48 - (count.visible ? count.width + 12 : 0)
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: Theme.labelFont
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: Theme.ink
                        selectionColor: Theme.gum
                        selectedTextColor: Theme.ink
                        cursorDelegate: Rectangle {
                            width: 2
                            radius: 1
                            color: Theme.gumDeep
                        }
                    }

                    Text {
                        x: input.x + 4
                        width: input.width - 4
                        anchors.verticalCenter: input.verticalCenter
                        visible: input.text === ""
                        elide: Text.ElideRight
                        text: Launcher.menu ? Launcher.menu.placeholder : "Choisis une carte…"
                        font: input.font
                        color: Theme.faded(Theme.inkDim, 0.75)
                    }
                }

                Text {
                    id: message
                    y: field.y + field.height + 12
                    width: parent.width
                    visible: text !== ""
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: Launcher.menu?.message ?? ""
                    font.family: Theme.valueFont
                    font.pixelSize: 14
                    font.italic: true
                    color: Theme.inkDim
                }

                ListView {
                    id: list
                    y: table.asked + 12
                    width: parent.width
                    // Whole rows only, as many as fit above the hint.
                    height: Launcher.hasList ? Math.floor((hint.y - 10 - y) / table.rowHeight) * table.rowHeight : 0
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
                        readonly property real labelX: hasIcon ? 80 : 42

                        width: list.width
                        height: table.rowHeight

                        // The selected row lies on a strand of gum.
                        Gum {
                            anchors.fill: parent
                            anchors.topMargin: 4
                            anchors.bottomMargin: 4
                            visible: row.isSelected
                            tint: Theme.gumLight
                            deep: Theme.gum
                        }

                        // Each row is dealt a suit; a menu marks its own rows, with a red
                        // heart for the urgent ones and a gold star for the finished ones.
                        Text {
                            x: 14
                            width: 18
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: row.isActive ? "★" : row.isUrgent ? "♥" : Theme.suit(row.index)
                            font.family: Theme.suitFont
                            font.pixelSize: 17
                            color: row.isActive ? Qt.darker(Theme.gold, 1.25) : row.isUrgent ? Theme.red : Theme.suitColor(row.index)
                            opacity: row.isSelected || row.isActive || row.isUrgent ? 1 : 0.5
                        }

                        IconImage {
                            x: 42
                            anchors.verticalCenter: parent.verticalCenter
                            visible: row.hasIcon
                            implicitSize: 28
                            source: visible ? Quickshell.iconPath(row.modelData.icon, "application-x-executable") : ""
                        }

                        Text {
                            id: name
                            x: row.labelX
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, (parent.width - row.labelX - 18) * (row.modelData.detail === "" ? 1 : 0.62))
                            elide: Text.ElideRight
                            text: row.modelData.label
                            font.family: Theme.labelFont
                            font.pixelSize: 15
                            font.weight: row.isSelected ? Font.Bold : Font.Medium
                            color: row.isUrgent ? Theme.red : Theme.ink
                        }

                        Text {
                            anchors.left: name.right
                            anchors.leftMargin: 12
                            anchors.right: parent.right
                            anchors.rightMargin: 18
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideRight
                            text: row.modelData.detail
                            font.family: Theme.valueFont
                            font.pixelSize: 13
                            font.italic: true
                            color: row.isSelected ? Theme.ink : Theme.inkDim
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
                    y: parent.height - height - (Launcher.hasList ? 48 : 40)
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
                    font.family: Theme.labelFont
                    font.pixelSize: 11
                    font.letterSpacing: 0.5
                    color: Theme.inkDim
                }
            }
        }
    }
}
