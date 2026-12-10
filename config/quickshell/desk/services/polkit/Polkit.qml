pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Polkit

// The polkit agent of the session, without its looks: programs that need a privilege ask
// through it for the password of the user.
Singleton {
    // The request in progress, null when there is none.
    readonly property var flow: agent.flow
    readonly property bool active: agent.isActive

    // False when another agent already serves the session.
    readonly property bool registered: agent.isRegistered

    PolkitAgent {
        id: agent
    }
}
