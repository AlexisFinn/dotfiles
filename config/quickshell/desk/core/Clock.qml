pragma Singleton

import QtQuick
import Quickshell

// The time, to the minute.
Singleton {
    readonly property date now: clock.date
    readonly property var locale: Qt.locale("fr_FR")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
