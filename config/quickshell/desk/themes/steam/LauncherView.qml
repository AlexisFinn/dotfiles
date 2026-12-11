import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// The launcher: a hatch in a brass frame. Its two iron leaves part as `shown` goes from 0 to 1,
// each driven along its rack by a pinion on the top beam, which a larger wheel turns with; behind
// them are the matches, the selected one on a polished brass nameplate. The wheels turn only
// while the leaves move.
Item {
    id: hatch

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.4
    readonly property int rowHeight: 44
    readonly property int openDuration: 420
    readonly property int closeDuration: 260

    property real shown: 1

    // The opening of the frame, which the leaves close.
    readonly property int openingWidth: Launcher.hasList ? 760 : 560
    readonly property int openingHeight: Launcher.hasList ? 508 : 96 + (message.visible ? message.height + 8 : 0)

    readonly property int beam: 30
    // The room the wheels take above the frame, and beside it.
    readonly property int headroom: 78
    readonly property int sideroom: 40

    // How far each leaf has slid into its side of the frame, and how far it goes.
    readonly property real travel: openingWidth / 2
    readonly property real slid: travel * Math.max(0, Math.min(1, shown / 0.9))
    readonly property real lit: Math.max(0, Math.min(1, (shown - 0.75) / 0.25))

    // A tooth of the racks and of the wheels, along their pitch line.
    readonly property real pitch: 15.7

    width: openingWidth + 2 * (beam + sideroom)
    height: headroom + openingHeight + 2 * beam + 16

    // The frame: four brass beams, worn, over their shadow.
    Item {
        id: frame
        x: hatch.sideroom
        y: hatch.headroom
        width: parent.width - 2 * hatch.sideroom
        height: hatch.openingHeight + 2 * hatch.beam

        Rectangle {
            x: 5
            y: 9
            width: parent.width
            height: parent.height
            radius: 6
            color: "black"
            opacity: 0.55
        }

        // What is behind the leaves: the dark of the machine.
        Rectangle {
            anchors.fill: parent
            anchors.margins: hatch.beam - 2
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(0.02, 0.012, 0.008, 0.97) }
                GradientStop { position: 0.12; color: Qt.rgba(0.07, 0.045, 0.03, 0.97) }
                GradientStop { position: 1; color: Qt.rgba(0.1, 0.06, 0.04, 0.97) }
            }
        }
    }

    Item {
        id: opening
        x: frame.x + hatch.beam
        y: frame.y + hatch.beam
        width: hatch.openingWidth
        height: hatch.openingHeight
        clip: true

        Item {
            id: inside
            anchors.fill: parent
            anchors.margins: 28
            anchors.topMargin: 24
            anchors.bottomMargin: 14

            Slot {
                id: field
                width: parent.width

                Text {
                    id: count
                    anchors.right: parent.right
                    anchors.rightMargin: 9
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Launcher.hasList
                    text: Launcher.results.length + " / " + Launcher.rows.length
                    font.family: Theme.valueFont
                    font.pixelSize: 12
                    color: Theme.gilt
                    opacity: 0.6
                }

                SearchInput {
                    id: input
                    x: 11
                    width: parent.width - 22 - (count.visible ? count.width + 12 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.fieldFont
                    font.pixelSize: 18
                    font.letterSpacing: 1.2
                    color: Theme.glow
                    selectionColor: Theme.bronze
                    selectedTextColor: Theme.cream
                    cursorDelegate: Rectangle {
                        width: 2
                        color: Theme.glow
                    }
                }

                Text {
                    x: input.x + 8
                    width: input.width - 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: input.text === ""
                    elide: Text.ElideRight
                    text: Launcher.menu ? Launcher.menu.placeholder : "Quelle machine ?"
                    font: input.font
                    color: Theme.gilt
                    opacity: 0.4
                }
            }

            Text {
                id: message
                y: field.y + field.height + 8
                width: parent.width
                visible: text !== ""
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: Launcher.menu?.message ?? ""
                font.family: Theme.valueFont
                font.pixelSize: 13
                font.italic: true
                color: Theme.gilt
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.8)
            }

            ListView {
                id: list
                y: message.visible ? message.y + message.height + 6 : field.y + field.height + 8
                width: parent.width
                height: Math.floor((parent.height - y) / hatch.rowHeight) * hatch.rowHeight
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
                    readonly property bool isMarked: isUrgent || isActive
                    readonly property real labelX: modelData.icon !== "" ? 72 : 52

                    width: list.width
                    height: hatch.rowHeight

                    // The selected row is a polished brass nameplate, screwed at both ends.
                    Item {
                        anchors.fill: parent
                        anchors.topMargin: 3
                        anchors.bottomMargin: 3
                        visible: row.isSelected

                        Rectangle {
                            x: 2
                            y: 3
                            width: parent.width
                            height: parent.height
                            radius: 4
                            color: "black"
                            opacity: 0.55
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: 4
                            border.width: 1
                            border.color: Qt.rgba(0.1, 0.06, 0.02, 0.9)
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.hsla(0.118, 0.66, 0.68, 1) }
                                GradientStop { position: 0.14; color: Qt.hsla(0.115, 0.52, 0.56, 1) }
                                GradientStop { position: 0.6; color: Qt.hsla(0.11, 0.48, 0.45, 1) }
                                GradientStop { position: 1; color: Qt.hsla(0.1, 0.5, 0.28, 1) }
                            }
                        }

                        // The wear of the frame's own brass, over the polish.
                        Image {
                            anchors.fill: parent
                            anchors.margins: 2
                            source: Qt.resolvedUrl("assets/bar.jpg")
                            mipmap: true
                            opacity: 0.2
                        }

                        Rectangle {
                            x: 4
                            y: 1.5
                            width: parent.width - 8
                            height: 1
                            color: Qt.rgba(1, 0.96, 0.8, 0.55)
                        }

                        Screw {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            turn: 35
                        }

                        Screw {
                            x: parent.width - 18
                            anchors.verticalCenter: parent.verticalCenter
                            turn: -20
                        }
                    }

                    // An engraved groove under the other rows.
                    Rectangle {
                        x: 8
                        y: parent.height - 1
                        width: parent.width - 16
                        height: 1
                        visible: !row.isSelected
                        color: Qt.rgba(0, 0, 0, 0.35)
                    }

                    // A menu lights the rows it marks: red for urgent, green for done.
                    Lamp {
                        x: 30
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.isMarked
                        tint: row.isUrgent ? Theme.alert : Theme.done
                        level: 1
                    }

                    IconImage {
                        x: 32
                        anchors.verticalCenter: parent.verticalCenter
                        visible: row.modelData.icon !== ""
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
                        font.family: Theme.labelFont
                        font.pixelSize: 18
                        font.letterSpacing: 0.6
                        font.bold: row.isSelected
                        color: row.isSelected ? Theme.engraved : Theme.gilt
                        style: Text.Raised
                        styleColor: row.isSelected ? Qt.rgba(1, 0.95, 0.75, 0.35) : Qt.rgba(0, 0, 0, 0.8)
                    }

                    Text {
                        anchors.left: name.right
                        anchors.leftMargin: 14
                        anchors.right: parent.right
                        anchors.rightMargin: 30
                        anchors.baseline: name.baseline
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideRight
                        text: row.modelData.detail
                        font.family: Theme.valueFont
                        font.pixelSize: 13
                        font.italic: true
                        color: row.isSelected ? Theme.engraved : Theme.gilt
                        opacity: row.isSelected ? 0.85 : 0.6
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

        // The leaves, which slide out of sight into the sides of the frame.
        Repeater {
            model: [-1, 1]

            Shutter {
                required property int modelData

                x: modelData < 0 ? -hatch.slid : hatch.travel + hatch.slid
                width: hatch.travel
                height: parent.height
                side: modelData
                pitch: hatch.pitch
                visible: hatch.slid < hatch.travel
            }
        }
    }

    // The beams, over the edges of the opening.
    Repeater {
        model: [
            {
                across: true,
                at: 0
            },
            {
                across: true,
                at: 1
            },
            {
                across: false,
                at: 0
            },
            {
                across: false,
                at: 1
            }
        ]

        Rectangle {
            id: girder
            required property var modelData

            x: frame.x + (modelData.across ? 0 : modelData.at * (frame.width - width))
            y: frame.y + (modelData.across ? modelData.at * (frame.height - height) : 0)
            width: modelData.across ? frame.width : hatch.beam
            height: modelData.across ? hatch.beam : frame.height
            radius: 5
            border.width: 1
            border.color: Qt.rgba(0.08, 0.05, 0.02, 0.9)
            gradient: Gradient {
                orientation: girder.modelData.across ? Gradient.Vertical : Gradient.Horizontal
                GradientStop { position: 0; color: Theme.brassLight }
                GradientStop { position: 0.2; color: Theme.brass }
                GradientStop { position: 0.75; color: Qt.darker(Theme.brass, 1.25) }
                GradientStop { position: 1; color: Theme.brassDark }
            }

            // The wear of old brass.
            Image {
                anchors.centerIn: parent
                width: girder.modelData.across ? parent.width - 4 : parent.height - 4
                height: hatch.beam - 4
                rotation: girder.modelData.across ? 0 : 90
                source: Qt.resolvedUrl("assets/bar.jpg")
                mipmap: true
                opacity: 0.3
            }
        }
    }

    // A screw holds each corner of the frame.
    Repeater {
        model: [[0, 0, 20], [1, 0, -40], [0, 1, 70], [1, 1, 5]]

        Screw {
            required property var modelData

            x: frame.x + 9 + modelData[0] * (frame.width - 30)
            y: frame.y + 9 + modelData[1] * (frame.height - 30)
            width: 12
            height: 12
            turn: modelData[2]
        }
    }

    // The keys, engraved in the bottom beam between two lamps that light once the hatch is open.
    Text {
        id: keys
        anchors.horizontalCenter: frame.horizontalCenter
        y: frame.y + frame.height - hatch.beam
        height: hatch.beam
        verticalAlignment: Text.AlignVCenter
        text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
        font.family: Theme.labelFont
        font.pixelSize: 13
        font.letterSpacing: 0.6
        font.bold: true
        color: Theme.engraved
        style: Text.Raised
        styleColor: Qt.rgba(1, 0.95, 0.75, 0.3)
    }

    Repeater {
        model: [keys.x - 26, keys.x + keys.width + 17]

        Lamp {
            required property real modelData

            x: modelData
            y: keys.y + (keys.height - height) / 2
            level: hatch.lit
        }
    }

    // What is asked, on a nameplate in the middle of the top beam.
    Nameplate {
        anchors.horizontalCenter: frame.horizontalCenter
        y: frame.y - 1
        height: hatch.beam + 2
        label: Launcher.menu ? Launcher.menu.prompt : "Machines"
    }

    // The gear trains, one on each side of the top beam: the pinion rolls on the rack of its
    // leaf, and turns the larger wheel beside it the other way.
    Repeater {
        model: [-1, 1]

        Item {
            id: train
            required property int modelData

            readonly property real pinionTurn: -modelData * hatch.slid / pinion.pitchRadius * 180 / Math.PI

            // The pinion stands over its leaf, its lowest teeth in the rack.
            x: opening.x + (modelData < 0 ? 112 : hatch.openingWidth - 112)
            y: opening.y + 12 - pinion.outerRadius

            Gear {
                x: train.modelData * (pinion.pitchRadius + pitchRadius) - width / 2
                y: -height / 2
                teeth: 26
                pitch: hatch.pitch
                spokes: train.modelData < 0 ? 5 : 6
                turn: -train.pinionTurn * pinion.teeth / teeth + 180 / teeth
            }

            Gear {
                id: pinion
                x: -width / 2
                y: -height / 2
                teeth: 16
                pitch: hatch.pitch
                turn: train.pinionTurn
            }
        }
    }
}
