import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets
import "Vine.js" as Vine

// The launcher: a plant of the meadow that grows out of the bottom of the screen. Its great
// dark leaf bears what is asked and the matches, the selected one on a band of sage; two paler
// leaves spread behind it, tufts of grass hide its foot and flowers open there last.
//
// `shown` goes from 0, nothing above the ground, to 1, the plant full grown.
Item {
    id: plant

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.4
    readonly property int rowHeight: 44
    readonly property int openDuration: 380
    readonly property int closeDuration: 220

    property real shown: 1

    // The great leaf, without the room its canvas keeps around it.
    readonly property int leafWidth: Launcher.hasList ? 700 : 520
    readonly property int leafHeight: Launcher.hasList ? 760 : 540

    // The foot of the plant: how much of it stays below the base of the leaves.
    readonly property int foot: 40
    readonly property real baseX: width / 2
    readonly property real baseY: height - foot

    width: leafWidth + 300
    height: leafHeight + foot + 12

    // How far a part of the plant has grown, when it grows while `shown` goes from `from` to
    // `to`.
    function grown(from: real, to: real): real {
        return Math.max(0, Math.min(1, (shown - from) / (to - from)));
    }

    // The same, for what opens with a little spring.
    function sprung(from: real, to: real): real {
        const rest = grown(from, to) - 1;
        return 1 + 2.7 * rest * rest * rest + 1.7 * rest * rest;
    }

    // The leaves behind: they come up folded against the great leaf and spread as they grow.
    Repeater {
        model: [
            {
                side: -1,
                width: 0.46,
                height: 0.76,
                spread: 50,
                from: 0,
                to: 0.6
            },
            {
                side: 1,
                width: 0.42,
                height: 0.68,
                spread: 55,
                from: 0.08,
                to: 0.7
            }
        ]

        Blade {
            id: back
            required property var modelData
            readonly property real growth: plant.grown(modelData.from, modelData.to)

            x: plant.baseX - width / 2 + modelData.side * 14
            y: plant.baseY - height + pad
            width: plant.leafWidth * modelData.width
            height: plant.leafHeight * modelData.height
            visible: growth > 0
            transformOrigin: Item.Bottom
            scale: growth
            rotation: modelData.side * modelData.spread * (0.3 + 0.7 * growth)
        }
    }

    // The flower stalks, which come out from behind the great leaf on either side.
    Repeater {
        model: [
            {
                side: 1,
                reach: 0.47,
                rise: 0.72,
                radius: 42,
                from: 0.1
            },
            {
                side: -1,
                reach: 0.52,
                rise: 0.5,
                radius: 34,
                from: 0.2
            }
        ]

        Stalk {
            required property var modelData

            x: modelData.side > 0 ? plant.baseX + 16 : plant.baseX - 16 - width
            y: plant.baseY - height
            width: plant.leafWidth * modelData.reach + 62 + modelData.radius
            height: plant.leafHeight * modelData.rise
            side: modelData.side
            radius: modelData.radius
            visible: scale > 0
            scale: plant.grown(modelData.from, 0.8)
            rotation: -modelData.side * 18 * (1 - plant.grown(modelData.from, 0.9))
            bloom: plant.sprung(0.72, 1)
        }
    }

    // The great leaf: it shoots up narrow, then broadens.
    Blade {
        id: leaf
        x: plant.baseX - width / 2
        y: plant.baseY - height + pad
        width: plant.leafWidth + 2 * pad
        height: plant.leafHeight + 2 * pad
        visible: plant.shown > 0
        fill: Theme.blade
        light: Theme.bladeLight
        rim: Theme.leafDeep
        vein: Theme.faded(Theme.leaf, 0.13)
        veins: 7

        transform: [
            Scale {
                origin.x: leaf.width / 2
                origin.y: leaf.height - leaf.pad
                xScale: 0.12 + 0.88 * plant.grown(0.2, 1)
                yScale: plant.grown(0, 0.85)
            },
            Rotation {
                origin.x: leaf.width / 2
                origin.y: leaf.height - leaf.pad
                angle: -7 * (1 - plant.grown(0, 1))
            }
        ]

        // What the leaf bears, in a column that fits inside its outline: the title where the
        // leaf is still narrow, the field and the list in its broad middle.
        Item {
            id: opening
            x: (parent.width - width) / 2
            y: leaf.pad
            width: Math.round(plant.leafWidth * 0.69)
            height: plant.leafHeight
            opacity: plant.grown(0.7, 1)

            // What is asked, between two leaves.
            Row {
                id: header
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.round(plant.leafHeight * 0.16)
                height: 24
                spacing: 10

                Sprout {
                    anchors.verticalCenter: parent.verticalCenter
                    stage: 1
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                    font.family: Theme.labelFont
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 2.5
                    color: Theme.petal
                }

                Sprout {
                    anchors.verticalCenter: parent.verticalCenter
                    stage: 1
                }
            }

            // The search field: a shaded hollow edged with sage.
            Rectangle {
                id: field
                y: Math.round(plant.leafHeight * 0.325)
                width: parent.width
                height: 44
                radius: height / 2
                color: Qt.rgba(0, 0, 0, 0.28)
                border.width: 1
                border.color: Theme.faded(Theme.leaf, input.text === "" ? 0.35 : 0.65)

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
                    selectionColor: Theme.leafDeep
                    selectedTextColor: Theme.text
                    cursorDelegate: Rectangle {
                        width: 2
                        radius: 1
                        color: Theme.petal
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
                height: Math.floor((hint.y - 8 - y) / plant.rowHeight) * plant.rowHeight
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
                    height: plant.rowHeight

                    // The selected row lies on a sage leaf-green band.
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 3
                        anchors.bottomMargin: 3
                        radius: height / 2
                        visible: row.isSelected
                        color: Theme.faded(Theme.leaf, 0.2)
                        border.width: 1
                        border.color: Theme.faded(Theme.leaf, 0.6)
                    }

                    // A blossom marks the selected row; a menu marks its own rows, a red
                    // flower for the urgent ones and green leaves for the finished ones.
                    Sprout {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.isSelected || row.isUrgent || row.isActive
                        stage: row.isUrgent || !row.isActive ? 2 : 1
                        tint: row.isUrgent ? Theme.alert : Theme.petal
                        tintDeep: row.isUrgent ? Theme.alertDeep : Theme.petalDeep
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
                y: plant.leafHeight - 92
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

    // The grass about the foot of the plant.
    Repeater {
        model: [
            {
                at: -0.34,
                width: 340,
                height: 190,
                lean: -0.25,
                count: 9,
                to: 0.5
            },
            {
                at: 0.36,
                width: 320,
                height: 170,
                lean: 0.3,
                count: 8,
                to: 0.6
            },
            {
                at: 0.02,
                width: 260,
                height: 120,
                lean: 0,
                count: 9,
                to: 0.45
            }
        ]

        Tuft {
            required property var modelData

            x: plant.baseX + modelData.at * plant.leafWidth - width / 2
            y: plant.height - height
            width: modelData.width
            height: modelData.height
            lean: modelData.lean
            count: modelData.count
            visible: scale > 0
            transformOrigin: Item.Bottom
            scale: plant.grown(0, modelData.to)
        }
    }

    // The flowers at the foot, which open once the plant has grown.
    Repeater {
        model: [
            {
                at: -0.4,
                up: 84,
                radius: 52,
                turn: 0.3,
                from: 0.55
            },
            {
                at: 0.43,
                up: 66,
                radius: 40,
                turn: 1.2,
                from: 0.68
            },
            {
                at: -0.19,
                up: 42,
                radius: 30,
                turn: 2,
                from: 0.62
            },
            {
                at: 0.22,
                up: 38,
                radius: 24,
                turn: 0.8,
                from: 0.74
            },
            {
                at: -0.58,
                up: 32,
                radius: 20,
                turn: 2.6,
                from: 0.7
            }
        ]

        Bloom {
            required property var modelData

            x: plant.baseX + modelData.at * plant.leafWidth - width / 2
            y: plant.height - modelData.up - height / 2
            radius: modelData.radius
            turn: modelData.turn
            visible: scale > 0
            scale: plant.sprung(modelData.from, Math.min(1, modelData.from + 0.3))
            rotation: -40 * (1 - plant.grown(modelData.from, 1))
        }
    }
}
