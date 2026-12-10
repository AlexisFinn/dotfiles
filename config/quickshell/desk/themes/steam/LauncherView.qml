import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs.services.launcher
import qs.widgets

// The launcher: the wallpaper's frame of brass pipes and gears, with the
// matches listed in its opening and the selected one on a polished brass nameplate.
Item {
    id: console_
    width: 1084
    height: 692

    // How dark the screen goes behind the launcher.
    readonly property real backdrop: 0.4
    readonly property int rowHeight: 44

    // The picture is transparent beyond the frame's outline, gears included; it casts a shadow.
    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("assets/frame.webp")
        mipmap: true
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "black"
            shadowOpacity: 0.75
            shadowBlur: 0.7
            shadowHorizontalOffset: 5
            shadowVerticalOffset: 9
            autoPaddingEnabled: true
        }
    }

    // The opening of the frame, clear of the gears that reach into its lower corners.
    Item {
        id: opening
        x: 262
        y: 166
        width: 548
        height: 392

        // What is asked, engraved between two rules, and how many rows match.
        Item {
            id: header
            width: parent.width
            height: 22

            Text {
                id: title
                anchors.centerIn: parent
                text: Launcher.menu ? Launcher.menu.prompt : "Machines"
                font.family: Theme.labelFont
                font.pixelSize: 16
                font.letterSpacing: 3
                color: Theme.gilt
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.8)
            }

            Repeater {
                model: [0, title.x + title.width + 14]

                Item {
                    required property real modelData
                    x: modelData
                    y: header.height / 2
                    width: title.x - 14
                    height: 2

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Qt.rgba(0, 0, 0, 0.6)
                    }

                    Rectangle {
                        y: 1
                        width: parent.width
                        height: 1
                        color: Qt.rgba(Theme.gilt.r, Theme.gilt.g, Theme.gilt.b, 0.35)
                    }
                }
            }
        }

        // The search field: a slot cut in a worn brass bar.
        Item {
            id: field
            y: Launcher.hasList ? header.height + 8 : (parent.height - height) / 2
            width: parent.width
            height: 44

            Image {
                anchors.fill: parent
                source: Qt.resolvedUrl("assets/bar.jpg")
                mipmap: true
            }

            Rectangle {
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Qt.rgba(0, 0, 0, 0.75)
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 7
                radius: 3
                color: Qt.rgba(0.05, 0.03, 0.02, 0.92)
                border.width: 1
                border.color: Qt.rgba(0, 0, 0, 0.9)

                Rectangle {
                    x: 1
                    y: parent.height - 1
                    width: parent.width - 2
                    height: 1
                    color: Qt.rgba(Theme.gilt.r, Theme.gilt.g, Theme.gilt.b, 0.4)
                }
            }

            Text {
                id: count
                anchors.right: parent.right
                anchors.rightMargin: 16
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
                x: 18
                width: parent.width - 36 - (count.visible ? count.width + 12 : 0)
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
            height: parent.height - y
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
                height: console_.rowHeight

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

                    Repeater {
                        model: [10, parent.width - 18]

                        Rectangle {
                            required property real modelData
                            x: modelData
                            anchors.verticalCenter: parent.verticalCenter
                            width: 8
                            height: 8
                            radius: 4
                            border.width: 1
                            border.color: Qt.rgba(0.1, 0.06, 0.02, 0.85)
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.hsla(0.118, 0.6, 0.72, 1) }
                                GradientStop { position: 1; color: Qt.hsla(0.1, 0.5, 0.3, 1) }
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                width: 6
                                height: 1
                                rotation: modelData === 10 ? 35 : -20
                                color: Qt.rgba(0.1, 0.06, 0.02, 0.8)
                            }
                        }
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

    // The keys, engraved on the worn bar under the opening.
    Text {
        x: 404
        y: 580
        width: 330
        height: 30
        horizontalAlignment: Text.AlignHCenter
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
}
