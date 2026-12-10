import QtQuick
import qs.services.polkit

// The answer field of the polkit dialog, wired to the request in progress: Enter sends the
// answer, Escape cancels the request, and the field empties each time an answer is asked for.
// A theme gives it its font and colours.
TextInput {
    id: input

    readonly property var flow: Polkit.flow

    clip: true
    focus: true
    echoMode: flow?.responseVisible ? TextInput.Normal : TextInput.Password
    passwordCharacter: "•"
    enabled: flow?.isResponseRequired ?? false

    onAccepted: {
        if (flow?.isResponseRequired)
            flow.submit(text);
    }

    Keys.onEscapePressed: flow?.cancelAuthenticationRequest()

    onEnabledChanged: {
        if (enabled) {
            text = "";
            forceActiveFocus();
        }
    }

    Component.onCompleted: forceActiveFocus()
}
