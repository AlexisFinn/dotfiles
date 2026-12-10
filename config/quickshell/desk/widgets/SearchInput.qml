import QtQuick
import qs.services.launcher

// The text field of the launcher, wired to its search and its keys. A theme gives it its font
// and colours.
TextInput {
    id: input

    clip: true

    onTextChanged: {
        Launcher.query = text;
        Launcher.selected = 0;
    }

    Keys.onPressed: event => {
        const control = event.modifiers & Qt.ControlModifier;
        if (event.key === Qt.Key_Escape) {
            Launcher.dismiss();
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            Launcher.accept();
        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || (control && event.key === Qt.Key_N)) {
            Launcher.move(1);
        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (control && event.key === Qt.Key_P)) {
            Launcher.move(-1);
        } else {
            return;
        }
        event.accepted = true;
    }

    function reset() {
        text = "";
        forceActiveFocus();
    }

    Component.onCompleted: reset()

    Connections {
        target: Launcher
        function onShown() {
            input.reset();
        }
    }
}
