import QtQuick
import qs.core
import "Sky.js" as Sky

// The workspaces of `model` as a constellation: one star each, at uneven heights, joined in
// order by fine lines, with their names under them. `screenName` is the screen it stands on.
Item {
    id: root

    property var model: []
    property string screenName

    // Counts the stars that came and went, so that the lines find their ends again.
    property int laid: 0

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.panelHeight

    Repeater {
        model: Math.max(stars.count - 1, 0)

        Link {
            required property int index
            readonly property Item from: (root.laid, stars.itemAt(index))
            readonly property Item to: (root.laid, stars.itemAt(index + 1))

            visible: from !== null && to !== null
            fromX: from ? from.x + from.starX : 0
            fromY: from?.starY ?? 0
            toX: to ? to.x + to.starX : 0
            toY: to?.starY ?? 0
            fromGap: from?.clearance ?? 0
            toGap: to?.clearance ?? 0
            color: Theme.faded(Theme.gold, 0.55)
        }
    }

    Row {
        id: row
        height: parent.height

        Repeater {
            id: stars
            model: root.model
            onItemAdded: root.laid++
            onItemRemoved: root.laid++

            WorkspaceStar {
                required property var modelData
                required property int index
                label: modelData.name
                shown: Workspaces.shownOn(modelData, root.screenName)
                lit: modelData.active
                focused: modelData.focused
                occupied: modelData.toplevels.values.length > 0
                urgent: modelData.urgent
                rise: Math.round(5 * Sky.noise(index * 3.7 + 1)) - 1
                turn: Sky.noise(index * 1.3 + 2) - 0.5
            }
        }
    }
}
