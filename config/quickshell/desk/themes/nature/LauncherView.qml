import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets
import "Vine.js" as Vine

// The launcher: a dark pane wreathed by the vine, in bloom at two
// corners, with the matches listed inside and the selected one on a band of sage.
Item {
    id: bower
    width: 640
    height: Launcher.hasList ? 600 : 210 + (message.visible ? message.height + 8 : 0)

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.35
    readonly property int rowHeight: 44

    // How far the pane sits inside the bower, leaving room for the vine around it.
    readonly property int margin: 22
    readonly property int radius: 24

    Rectangle {
        x: bower.margin + 4
        y: bower.margin + 8
        width: pane.width
        height: pane.height
        radius: bower.radius
        color: "black"
        opacity: 0.4
    }

    Rectangle {
        id: pane
        anchors.fill: parent
        anchors.margins: bower.margin
        radius: bower.radius
        color: Theme.faded(Theme.background, 0.94)
        border.width: 1
        border.color: Theme.faded(Theme.ink, 0.9)
    }

    // The vine twined round the pane, in bloom at two opposite corners, and a few petals
    // carried off by the wind.
    Canvas {
        id: garland
        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                garland.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            const m = bower.margin - 5;
            const path = Vine.roundedRectPath(m, m, width - 2 * m, height - 2 * m, bower.radius + 5);
            ctx.reset();
            Vine.vine(ctx, path, {
                wave: Vine.fittedWave(path.length, 46),
                amplitude: 3.2,
                leafLength: 15,
                leafWidth: 2.3,
                weight: 1.15,
                pale: Theme.stem,
                mid: Theme.stemDeep,
                light: Theme.leaf,
                dark: Theme.leafDeep,
                deep: Theme.leafShade
            });

            const flower = (x, y, r, turn) => Vine.blossom(ctx, x, y, r, Theme.petal, Theme.petalDeep, Theme.heart, turn);
            const sprig = (x, y, angle, length) => Vine.leaf(ctx, x, y, angle, length, 2.6, 0.9, Theme.leaf, Theme.leafDeep, Theme.stem);
            const cluster = (x, y, flip) => {
                sprig(x, y, flip ? 0.5 : Math.PI + 0.5, 20);
                sprig(x, y, flip ? -1.9 : Math.PI - 1.9, 17);
                flower(x + flip * 15, y + flip * 3, 9, 0.5);
                flower(x - flip * 3, y + flip * 15, 7, 1.3);
                flower(x, y, 12, 0.2);
                Vine.bud(ctx, x + flip * 27, y - flip * 3, 2, Theme.petalDeep);
                Vine.bud(ctx, x - flip * 5, y + flip * 27, 1.7, Theme.petalDeep);
            };
            cluster(m + 9, m + 9, 1);
            cluster(width - m - 9, height - m - 9, -1);

            for (const [fx, fy, turn] of [[0.2, 0.5, 0.4], [0.5, 0.32, 2.1], [0.71, 0.85, 1.2], [0.88, 0.18, 2.8]]) {
                ctx.save();
                ctx.translate(bower.margin + fx * pane.width, m - 6 + fy * 12);
                ctx.rotate(turn);
                ctx.beginPath();
                ctx.ellipse(-3, -1.6, 6, 3.2);
                ctx.fillStyle = Theme.faded(Theme.petal, 0.85);
                ctx.fill();
                ctx.restore();
            }
        }
    }

    Item {
        id: opening
        anchors.fill: pane
        anchors.margins: 26
        anchors.topMargin: 24
        anchors.bottomMargin: 18

        // What is asked, between two leaves.
        Row {
            id: header
            anchors.horizontalCenter: parent.horizontalCenter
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
            y: header.height + 12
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
                height: bower.rowHeight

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
