import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

// The screen-share picker started by the `share-picker` script: previews of the outputs (shot
// by the script) and of the windows (captured here), on a dark iron plate with brass fittings
// in the colours of the steampunk bar. The choice goes back to the script as JSON in the
// request's answer file; closing without writing it cancels the share.
ShellRoot {
    id: root

    readonly property var request: {
        try {
            return JSON.parse(requestFile.text());
        } catch (e) {
            return {
                outputs: [],
                windows: [],
                answer: ""
            };
        }
    }
    readonly property var palette: {
        try {
            return JSON.parse(paletteFile.text());
        } catch (e) {
            return {};
        }
    }

    // SHARE_PICKER_TAB and SHARE_PICKER_SCREEN open another tab or another screen, for testing.
    property int tab: Number(Quickshell.env("SHARE_PICKER_TAB") ?? 0)
    property bool remember: request.allowToken ?? false
    property bool done: false

    readonly property var items: tab === 0 ? request.outputs : request.windows
    readonly property var current: grid.currentIndex >= 0 ? items[grid.currentIndex] : null

    readonly property color accent: palette.color6 ?? "#debf84"
    readonly property color glow: Qt.hsla(Math.max(accent.hslHue - 0.025, 0), 0.95, 0.62, 1)
    readonly property color brass: Qt.hsla(0.105, 0.33, 0.44, 1)
    readonly property color brassLight: Qt.hsla(0.11, 0.42, 0.66, 1)
    readonly property color brassDark: Qt.hsla(0.095, 0.35, 0.24, 1)
    readonly property color iron: Qt.hsla(0.08, 0.10, 0.17, 1)
    readonly property color ironDark: Qt.hsla(0.08, 0.12, 0.07, 1)
    readonly property color gilt: Qt.hsla(0.115, 0.6, 0.76, 1)
    readonly property color dim: Qt.hsla(0.1, 0.15, 0.58, 1)
    readonly property color engraved: Qt.hsla(0.07, 0.5, 0.07, 1)
    readonly property string labelFont: "Latin Modern Roman Caps"
    readonly property string textFont: "C059"

    function finish(source) {
        if (done)
            return;
        done = true;
        if (!source || !request.answer) {
            Qt.quit();
            return;
        }
        answerFile.setText(JSON.stringify({
            source,
            remember
        }));
    }

    function share() {
        if (!current)
            return;
        finish(tab === 0 ? "screen:" + current.name : "window:" + current.handle);
    }

    function switchTab(next) {
        tab = next;
        grid.currentIndex = items.length ? 0 : -1;
    }

    FileView {
        id: requestFile
        path: Quickshell.env("SHARE_PICKER_REQUEST") ?? ""
        blockLoading: true
    }

    FileView {
        id: paletteFile
        path: Quickshell.env("HOME") + "/.cache/hypr-theme/colors.json"
        blockLoading: true
    }

    FileView {
        id: answerFile
        path: root.request.answer
        onSaved: Qt.quit()
        onSaveFailed: Qt.quit()
    }

    PanelWindow {
        id: window

        readonly property string screenName: Quickshell.env("SHARE_PICKER_SCREEN") ?? root.request.focused

        screen: Quickshell.screens.find(s => s.name === screenName) ?? Quickshell.screens[0]
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "share-picker"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: Qt.rgba(0, 0, 0, 0.55)

        MouseArea {
            anchors.fill: parent
            onClicked: root.finish("")
        }

        Rectangle {
            id: plate

            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 1180)
            height: Math.min(parent.height - 80, header.height + grid.rows * grid.cellHeight + footer.height + 120)
            radius: 12
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: root.iron
                }
                GradientStop {
                    position: 1
                    color: root.ironDark
                }
            }
            border.width: 3
            border.color: root.brass

            // Swallows clicks so that only the backdrop cancels.
            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 5
                radius: 8
                color: "transparent"
                border.width: 1
                border.color: root.brassDark
            }

            Repeater {
                model: 4
                delegate: Rivet {
                    required property int index
                    x: index % 2 ? plate.width - width - 10 : 10
                    y: index < 2 ? 10 : plate.height - height - 10
                }
            }

            Column {
                id: header

                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    topMargin: 22
                    leftMargin: 36
                    rightMargin: 36
                }
                spacing: 14

                Text {
                    text: "Partager l’écran"
                    color: root.gilt
                    font.family: root.labelFont
                    font.pixelSize: 26
                }

                Row {
                    spacing: 10

                    Repeater {
                        model: [`Écrans  ${root.request.outputs.length}`, `Fenêtres  ${root.request.windows.length}`]
                        delegate: Nameplate {
                            required property int index
                            required property string modelData
                            label: modelData
                            active: root.tab === index
                            onClicked: root.switchTab(index)
                        }
                    }
                }
            }

            GridView {
                id: grid

                readonly property int columns: root.tab === 0 ? Math.min(Math.max(root.items.length, 1), 3) : Math.max(2, Math.min(4, Math.floor(width / 260)))
                readonly property int rows: Math.min(Math.max(Math.ceil(root.items.length / columns), 1), 3)

                anchors {
                    top: header.bottom
                    bottom: footer.top
                    left: parent.left
                    right: parent.right
                    margins: 26
                }
                clip: true
                focus: true
                model: root.items
                cellWidth: Math.floor(width / columns)
                cellHeight: Math.floor(cellWidth * (root.tab === 0 ? 0.78 : 0.82))
                keyNavigationEnabled: true
                boundsBehavior: Flickable.StopAtBounds
                currentIndex: 0

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape)
                        root.finish("");
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                        root.share();
                    else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)
                        root.switchTab(1 - root.tab);
                    else
                        return;
                    event.accepted = true;
                }

                delegate: Item {
                    id: cell

                    required property int index
                    required property var modelData
                    readonly property bool selected: GridView.isCurrentItem
                    readonly property bool isOutput: root.tab === 0

                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        id: card

                        anchors.fill: parent
                        anchors.margins: 10
                        radius: 8
                        color: cell.selected ? Qt.rgba(root.glow.r, root.glow.g, root.glow.b, 0.10) : (hover.containsMouse ? Qt.rgba(1, 1, 1, 0.04) : "transparent")
                        border.width: cell.selected ? 2 : 1
                        border.color: cell.selected ? root.glow : root.brassDark

                        Rectangle {
                            id: screenBox

                            anchors {
                                top: parent.top
                                left: parent.left
                                right: parent.right
                                bottom: caption.top
                                margins: 10
                                bottomMargin: 8
                            }
                            radius: 4
                            color: "#0b0705"
                            border.width: 1
                            border.color: Qt.rgba(0, 0, 0, 0.8)

                            Image {
                                visible: cell.isOutput
                                anchors.fill: parent
                                anchors.margins: 3
                                source: cell.isOutput && cell.modelData.thumb ? "file://" + cell.modelData.thumb : ""
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                smooth: true
                                mipmap: true
                            }

                            ScreencopyView {
                                id: capture

                                readonly property var toplevel: cell.isOutput ? null : Hyprland.toplevels.values.find(t => t.address === cell.modelData.address) ?? null
                                readonly property real ratio: sourceSize.height > 0 ? sourceSize.width / sourceSize.height : 1.6
                                readonly property real boxRatio: (parent.width - 6) / (parent.height - 6)

                                visible: !cell.isOutput && hasContent
                                anchors.centerIn: parent
                                width: ratio > boxRatio ? parent.width - 6 : (parent.height - 6) * ratio
                                height: ratio > boxRatio ? (parent.width - 6) / ratio : parent.height - 6
                                captureSource: toplevel?.wayland ?? null
                                live: false
                            }

                            IconImage {
                                visible: !cell.isOutput && !capture.hasContent
                                anchors.centerIn: parent
                                implicitSize: Math.min(parent.width, parent.height) * 0.4
                                source: cell.isOutput ? "" : Quickshell.iconPath(DesktopEntries.heuristicLookup(cell.modelData["class"])?.icon ?? "", "application-x-executable")
                            }
                        }

                        Column {
                            id: caption

                            anchors {
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom
                                margins: 12
                            }
                            spacing: 2

                            Text {
                                width: parent.width
                                text: cell.isOutput ? (cell.modelData.name.startsWith("eDP") ? "Écran du portable" : (cell.modelData.model || cell.modelData.name)) : (cell.modelData.title || cell.modelData["class"])
                                color: cell.selected ? root.gilt : Qt.hsla(0.1, 0.2, 0.82, 1)
                                font.family: root.textFont
                                font.pixelSize: 15
                                elide: Text.ElideRight
                            }

                            Text {
                                width: parent.width
                                text: (cell.isOutput ? [cell.modelData.name, `${cell.modelData.width}×${cell.modelData.height}`, cell.modelData.workspace ? `bureau ${cell.modelData.workspace}` : ""] : [cell.modelData["class"], cell.modelData.workspace ? `bureau ${cell.modelData.workspace}` : ""]).filter(Boolean).join("  ·  ")
                                color: root.dim
                                font.family: root.textFont
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: hover

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: grid.currentIndex = cell.index
                            onDoubleClicked: {
                                grid.currentIndex = cell.index;
                                root.share();
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: root.items.length === 0
                    text: root.tab === 0 ? "Aucun écran à partager" : "Aucune fenêtre à partager"
                    color: root.dim
                    font.family: root.textFont
                    font.pixelSize: 16
                }
            }

            Item {
                id: footer

                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    leftMargin: 36
                    rightMargin: 36
                    bottomMargin: 24
                }
                height: 40

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        radius: 9
                        color: root.remember ? root.glow : root.ironDark
                        border.width: 2
                        border.color: root.brass
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Mémoriser ce choix pour cette application"
                        color: root.remember ? root.gilt : root.dim
                        font.family: root.textFont
                        font.pixelSize: 14
                    }

                    TapHandler {
                        onTapped: root.remember = !root.remember
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12

                    Nameplate {
                        label: "Zone…"
                        onClicked: root.finish("region")
                    }

                    Nameplate {
                        label: "Annuler"
                        onClicked: root.finish("")
                    }

                    Nameplate {
                        label: "Partager"
                        active: true
                        enabled: root.current !== null
                        onClicked: root.share()
                    }
                }
            }
        }
    }

    component Rivet: Rectangle {
        width: 9
        height: 9
        radius: 4.5
        gradient: Gradient {
            GradientStop {
                position: 0
                color: root.brassLight
            }
            GradientStop {
                position: 1
                color: root.brassDark
            }
        }
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.6)
    }

    // A brass plate with an engraved label, polished when active.
    component Nameplate: Rectangle {
        id: nameplate

        property string label
        property bool active: false
        signal clicked

        width: text.implicitWidth + 40
        height: 34
        radius: 5
        opacity: enabled ? 1 : 0.45
        gradient: Gradient {
            GradientStop {
                position: 0
                color: nameplate.active ? root.brassLight : Qt.darker(root.brass, area.containsMouse ? 1.1 : 1.4)
            }
            GradientStop {
                position: 1
                color: nameplate.active ? root.brass : Qt.darker(root.brassDark, area.containsMouse ? 1.1 : 1.4)
            }
        }
        border.width: 1
        border.color: Qt.rgba(0, 0, 0, 0.7)

        Rivet {
            width: 5
            height: 5
            anchors.verticalCenter: parent.verticalCenter
            x: 7
        }

        Rivet {
            width: 5
            height: 5
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width - 12
        }

        Text {
            id: text

            anchors.centerIn: parent
            text: nameplate.label
            color: nameplate.active ? root.engraved : root.gilt
            font.family: root.labelFont
            font.pixelSize: 16
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            onClicked: nameplate.clicked()
        }
    }
}
