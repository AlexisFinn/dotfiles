import QtQuick
import Quickshell.Widgets
import qs.core
import qs.services.notifications
import "Torii.js" as Torii

// The history of notifications as a tall shrine gate under the snow: its title on the tablet
// that hangs from the lintel, and the closed notifications listed between the posts from the
// newest down.
Item {
    id: shrine

    // The gate: its lintel spans the whole width and its posts stand `inset` in from the
    // sides; the tie beam, `tie` below the top of the gate, closes the top of the pane.
    // Snow lies up to `drift` deep along the ground.
    readonly property int gateTop: 12
    readonly property int sag: 8
    readonly property int lintel: 15
    readonly property int inset: 20
    readonly property int post: 13
    readonly property int tie: 52
    readonly property int tieDepth: 10
    readonly property int drift: 15

    implicitWidth: 440

    Rectangle {
        id: pane
        x: shrine.inset + shrine.post - 4
        y: shrine.gateTop + shrine.tie + 3
        width: parent.width - 2 * x
        height: parent.height - y - 4
        color: Theme.pane
    }

    Canvas {
        id: scene
        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        Connections {
            target: Theme
            function onPaletteChanged() {
                scene.requestPaint();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const tones = Theme.blossom;
            const tieTop = shrine.gateTop + shrine.tie;
            const tieOut = 15;

            Torii.gate(ctx, 0, shrine.gateTop, width, height - shrine.gateTop - 3, {
                sag: shrine.sag,
                lintel: shrine.lintel,
                slant: 8,
                inset: shrine.inset,
                post: shrine.post,
                lean: 3,
                tie: shrine.tie,
                tieDepth: shrine.tieDepth,
                tieOut,
                timber: Theme.timber,
                light: Theme.timberLight,
                deep: Theme.timberDeep
            });
            Torii.snowOn(ctx, 2, width - 2, Torii.lintelEdge(0, width, shrine.gateTop, shrine.sag), 8, 2, Theme.snow, Theme.snowShade);
            // Snow on the ends of the tie beam, which stick out of the posts.
            Torii.snowOn(ctx, shrine.inset - tieOut, shrine.inset + 3, () => tieTop, 3.6, 5, Theme.snow, Theme.snowShade);
            Torii.snowOn(ctx, width - shrine.inset - 3, width - shrine.inset + tieOut, () => tieTop, 3.6, 7.5, Theme.snow, Theme.snowShade);

            // The ground, with a few petals on the snow.
            const ground = height - 1.5;
            const lie = x => ground - Torii.drift(x, 3, width - 3, shrine.drift, 9);
            Torii.snowOn(ctx, 3, width - 3, () => ground, shrine.drift, 9, Theme.snow, Theme.snowShade);
            for (let index = 0; index < 5; index++) {
                const x = width * (0.12 + 0.8 * Torii.noise(index * 2.3 + 4));
                Torii.dab(ctx, x, lie(x) + 4 + 3 * Torii.noise(index + 9), 5, 2.4, Torii.noise(index) * 3, index % 3 ? tones.mid : tones.deep);
            }
        }
    }

    Tablet {
        anchors.horizontalCenter: parent.horizontalCenter
        y: shrine.gateTop + shrine.sag + shrine.lintel - 5
        height: shrine.tie - shrine.sag - shrine.lintel + 10
        text: "Notifications"
    }

    Text {
        anchors.centerIn: pane
        visible: Notifications.history.length === 0
        text: "Pas une trace dans la neige"
        font.family: Theme.valueFont
        font.pixelSize: 15
        font.italic: true
        color: Theme.textDim
    }

    ListView {
        id: list
        x: pane.x + 16
        y: pane.y + shrine.tieDepth + 12
        width: parent.width - 2 * x
        height: clear.y - 10 - y
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.history

        delegate: Item {
            id: entry

            required property var modelData
            required property int index

            width: list.width
            height: lines.implicitHeight + 20

            // A hairline of ice under each entry, dying out towards both ends.
            Rectangle {
                y: parent.height - 1
                width: parent.width
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.faded(Theme.ice, 0) }
                    GradientStop { position: 0.5; color: Theme.faded(Theme.ice, 0.28) }
                    GradientStop { position: 1; color: Theme.faded(Theme.ice, 0) }
                }
            }

            IconImage {
                id: picture
                y: 12
                implicitSize: 24
                visible: entry.modelData.icon !== ""
                source: entry.modelData.icon
            }

            Blossom {
                x: 1
                y: 12
                width: 22
                height: 22
                visible: !picture.visible
                stage: 2
                seed: 4
                tones: entry.modelData.critical ? ({
                            deep: Theme.alertDeep,
                            mid: Theme.alert,
                            pale: Qt.lighter(Theme.alert, 1.3)
                        }) : Theme.blossom
            }

            Column {
                id: lines
                x: 36
                y: 9
                width: parent.width - x
                spacing: 1

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: entry.modelData.summary
                    font.family: Theme.labelFont
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    color: entry.modelData.critical ? Theme.alert : Theme.text
                }

                Text {
                    width: parent.width
                    visible: text !== ""
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: entry.modelData.body
                    font.family: Theme.valueFont
                    font.pixelSize: 13
                    font.italic: true
                    color: Theme.textDim
                }

                Text {
                    text: entry.modelData.app + "   ·   " + Clock.locale.toString(new Date(entry.modelData.time), "ddd HH:mm")
                    font.family: Theme.labelFont
                    font.pixelSize: 10
                    font.letterSpacing: 0.6
                    color: Theme.textDim
                    opacity: 0.65
                }
            }
        }
    }

    Text {
        id: clear
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - shrine.drift - 12 - height
        visible: Notifications.history.length > 0
        text: "tout effacer"
        font.family: Theme.labelFont
        font.pixelSize: 11
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 2.5
        color: Theme.blush

        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            onClicked: Notifications.clearHistory()
        }
    }
}
