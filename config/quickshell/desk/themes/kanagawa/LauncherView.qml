import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets
import "Wave.js" as Wave

// The launcher: a print carried up by the sea. A sheet of paper bears what is asked and the
// matches, the selected one on a wash of pale blue beside a red seal; a swell rises behind it
// and another in front, the great wave rears up on its left and hangs its crest over the
// sheet, and the mountain shows far off on the right.
//
// `shown` goes from 0, a flat sea below the screen, to 1, the wave about to break.
Item {
    id: scene

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.3
    readonly property int rowHeight: 44
    readonly property int openDuration: 480
    readonly property int closeDuration: 260

    property real shown: 1

    readonly property int sheetWidth: Launcher.hasList ? 700 : 540
    // What the sheet shows above the front swell.
    readonly property real sheetHeight: hint.y + hint.height + 16
    // How much of the foot of the sheet the front swell hides.
    readonly property int draught: 96

    // The great wave is drawn for a sheet with its list and scaled for any other.
    readonly property real waveHeight: (draught + sheetHeight + 56) / (1 - 0.29)
    readonly property real waveScale: waveHeight / wave.height
    readonly property real sheetX: wave.hollowX * waveScale

    // The swells run past both sides of the launcher, to the edges of the widest screens.
    readonly property int seaWidth: 4200

    width: 2 * sheetX + sheetWidth
    height: waveHeight + 8

    // How far a part of the print has come, when it moves while `shown` goes from `from` to
    // `to`.
    function grown(from: real, to: real): real {
        return Math.max(0, Math.min(1, (shown - from) / (to - from)));
    }

    // The same, for what arrives with a little spring.
    function sprung(from: real, to: real): real {
        const rest = grown(from, to) - 1;
        return 1 + 2.7 * rest * rest * rest + 1.7 * rest * rest;
    }

    // The swell behind, pale with distance, and the mountain it lets through.
    Item {
        id: far
        x: (parent.width - width) / 2
        width: scene.seaWidth
        height: 250
        y: parent.height - height + (1 - scene.grown(0, 0.55)) * height

        Canvas {
            id: mountain
            x: (parent.width + scene.sheetWidth) / 2 + 150
            y: 6
            width: 150
            height: 70

            Connections {
                target: Theme
                function onPaletteChanged() {
                    mountain.requestPaint();
                }
            }

            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                Wave.fuji(ctx, width / 2, height + 4, width - 8, height - 6, {
                    ink: Theme.ink,
                    indigo: Theme.blue,
                    foam: Theme.foam
                });
            }
        }

        Swell {
            y: 50
            width: parent.width
            height: parent.height - y
            period: 310
            rise: 34
            lead: 120
            fills: [Theme.foam, Theme.pale, Theme.blue, Theme.pale, Theme.blue]
            step: [14, 16]
            clawed: false
            x: (1 - scene.grown(0, 1)) * 40
        }
    }

    // The sheet, which comes up out of the water a little askew and settles.
    Paper {
        id: sheet
        x: scene.sheetX
        y: scene.height - scene.draught - scene.sheetHeight
        width: scene.sheetWidth
        height: scene.sheetHeight + scene.draught
        margin: 7
        sky: 0.3

        transform: [
            Rotation {
                origin.x: sheet.width / 2
                origin.y: sheet.height
                angle: (1 - scene.sprung(0.2, 1)) * -5
            },
            Translate {
                y: (1 - scene.grown(0.2, 0.95)) * (sheet.height + 30)
            }
        ]

        Item {
            id: content
            x: 34
            width: parent.width - 2 * x
            height: scene.sheetHeight

            // What is asked, beside the seal of the scene.
            Row {
                id: header
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
                height: 30
                spacing: 12

                Seal {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 1
                    text: Launcher.menu ? Launcher.menu.prompt : "Applications"
                    font.family: Theme.labelFont
                    font.pixelSize: 19
                    font.weight: Font.Bold
                    font.letterSpacing: 3
                    font.capitalization: Font.AllUppercase
                    color: Theme.ink
                }
            }

            // The search field: a line of writing over a stroke of the brush.
            Item {
                id: field
                y: header.y + header.height + 12
                width: parent.width
                height: 42

                Rectangle {
                    y: parent.height - 3
                    width: parent.width
                    height: 2
                    radius: 1
                    color: Theme.indigo
                    opacity: input.text === "" ? 0.55 : 1
                }

                Text {
                    id: count
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Launcher.hasList
                    text: Launcher.results.length + " / " + Launcher.rows.length
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    font.italic: true
                    color: Theme.textDim
                }

                SearchInput {
                    id: input
                    x: 6
                    width: parent.width - 12 - (count.visible ? count.width + 14 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    font.family: Theme.labelFont
                    font.pixelSize: 18
                    color: Theme.ink
                    selectionColor: Theme.pale
                    selectedTextColor: Theme.ink
                    cursorDelegate: Rectangle {
                        width: 2
                        color: Theme.seal
                    }
                }

                Text {
                    x: input.x + 4
                    width: input.width - 4
                    anchors.verticalCenter: input.verticalCenter
                    visible: input.text === ""
                    elide: Text.ElideRight
                    text: Launcher.menu ? Launcher.menu.placeholder : "Que cherches-tu ?"
                    font.family: Theme.labelFont
                    font.pixelSize: 18
                    font.italic: true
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
                font.family: Theme.valueFont
                font.pixelSize: 14
                font.italic: true
                color: Theme.textDim
            }

            ListView {
                id: list
                y: (message.visible ? message.y + message.height : field.y + field.height) + 10
                width: parent.width
                height: Launcher.hasList ? 8 * scene.rowHeight : 0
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
                    height: scene.rowHeight

                    // The selected row lies on a wash of pale blue between two ink lines.
                    Rectangle {
                        anchors.fill: parent
                        anchors.topMargin: 3
                        anchors.bottomMargin: 3
                        visible: row.isSelected
                        color: Theme.faded(Theme.pale, 0.6)

                        Rectangle {
                            width: parent.width
                            height: 1.5
                            color: Theme.indigo
                        }

                        Rectangle {
                            y: parent.height - height
                            width: parent.width
                            height: 1.5
                            color: Theme.indigo
                        }
                    }

                    // A seal marks the selected row; a menu marks its own rows, in red for the
                    // urgent ones and in ochre for the finished ones.
                    Rectangle {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 12
                        height: 12
                        radius: 2
                        rotation: 45
                        visible: row.isSelected || row.isUrgent || row.isActive
                        color: row.isSelected || row.isUrgent ? Theme.seal : Theme.ochre
                        border.width: 1
                        border.color: Qt.darker(color, 1.35)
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
                        width: Math.min(implicitWidth, (parent.width - row.labelX - 16) * (row.modelData.detail === "" ? 1 : 0.6))
                        elide: Text.ElideRight
                        text: row.modelData.label
                        font.family: Theme.labelFont
                        font.pixelSize: 17
                        font.weight: row.isSelected ? Font.Bold : Font.Normal
                        color: row.isUrgent ? Theme.seal : row.isActive && !row.isSelected ? Qt.darker(Theme.ochre, 1.5) : Theme.ink
                    }

                    Text {
                        anchors.left: name.right
                        anchors.leftMargin: 14
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        elide: Text.ElideRight
                        text: row.modelData.detail
                        font.family: Theme.valueFont
                        font.pixelSize: 13
                        font.italic: true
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
                y: (Launcher.hasList ? list.y + list.height : message.visible ? message.y + message.height : field.y + field.height) + 10
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: (Launcher.hasList ? "Entrée  choisir   ·   Tab  suivant" : "Entrée  valider") + "   ·   Échap  fermer"
                font.family: Theme.valueFont
                font.pixelSize: 12
                font.italic: true
                font.letterSpacing: 0.5
                color: Theme.textDim
            }
        }
    }

    // The great wave: it rears up from the lower left corner and leans over the sheet.
    GreatWave {
        id: wave
        width: 590
        height: 870
        y: scene.height - height
        transformOrigin: Item.BottomLeft
        scale: scene.waveScale

        transform: [
            Rotation {
                origin.y: wave.height
                angle: (1 - scene.sprung(0.1, 0.95)) * -16
            },
            Translate {
                y: (1 - scene.grown(0, 0.7)) * scene.waveHeight * 0.92
            }
        ]
    }

    // The spray the crest throws over the hollow.
    Canvas {
        id: spray
        x: scene.sheetX + scene.sheetWidth * 0.3
        y: 20 * scene.waveScale
        width: scene.width - x - 30
        height: sheet.y - y - 8
        opacity: scene.grown(0.8, 1)
        visible: opacity > 0 && height > 20

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            Wave.spray(ctx, width, height, Math.round(width * height / 900), Theme.foam);
        }
    }

    // The swell in front, which hides the foot of the sheet and of the great wave.
    Swell {
        width: scene.seaWidth
        height: scene.draught + 4
        y: parent.height - height + (1 - scene.grown(0, 0.45)) * height
        x: (parent.width - width) / 2 + (1 - scene.grown(0, 1)) * -50
        period: 250
        rise: 40
        lead: 60
    }
}
