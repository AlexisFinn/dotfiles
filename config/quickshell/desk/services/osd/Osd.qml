pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// What the on-screen display has to say, without its looks: the volume of the default output
// and the state of the default microphone, each time one of them changes.
Singleton {
    id: root

    // "volume" for the output, "microphone" for the input.
    property string kind: "volume"
    // From 0 to 1, and above when the volume is boosted.
    property real level: 0
    property bool muted: false
    property bool shown: false

    readonly property var output: Pipewire.defaultAudioSink
    readonly property var input: Pipewire.defaultAudioSource

    // Whether changes are shown: not while the devices are being discovered, when their first
    // values arrive as changes.
    property bool armed: false

    onOutputChanged: arming.restart()
    onInputChanged: arming.restart()

    function show(what, audio) {
        if (!armed || !audio)
            return;
        kind = what;
        level = audio.volume;
        muted = audio.muted;
        shown = true;
        hiding.restart();
    }

    // The volume and the mute state of a device are known only once it is bound.
    PwObjectTracker {
        objects: [root.output, root.input]
    }

    Connections {
        target: root.output?.audio ?? null
        function onVolumeChanged() {
            root.show("volume", root.output.audio);
        }
        function onMutedChanged() {
            root.show("volume", root.output.audio);
        }
    }

    Connections {
        target: root.input?.audio ?? null
        function onVolumeChanged() {
            root.show("microphone", root.input.audio);
        }
        function onMutedChanged() {
            root.show("microphone", root.input.audio);
        }
    }

    Timer {
        id: arming
        interval: 1500
        running: true
        onRunningChanged: {
            if (running)
                root.armed = false;
        }
        onTriggered: root.armed = true
    }

    Timer {
        id: hiding
        interval: 1400
        onTriggered: root.shown = false
    }
}
