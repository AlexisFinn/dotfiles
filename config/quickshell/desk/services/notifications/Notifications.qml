pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification server, without its looks.
//
// A notification stays on screen until it is dismissed, whatever lifetime its sender asked
// for. Once closed it is kept in the history, which lasts across sessions.
// `qs ipc … call notifications dismissAll` closes those on screen, `… toggleHistory` shows the
// history, `… clearHistory` empties it.
Singleton {
    id: root

    // The notifications on screen, oldest first.
    property var popups: []

    // What was closed, newest first: plain records, safe to keep once the notification is gone.
    property var history: []
    property bool historyOpen: false

    // How many notifications were closed since the history was last looked at.
    property int unseen: 0

    onHistoryOpenChanged: {
        if (historyOpen)
            unseen = 0;
    }

    readonly property int historyLength: 50
    readonly property int historyDays: 7

    readonly property string sounds: "/usr/share/sounds/freedesktop/stereo/"

    function receive(notification) {
        notification.tracked = true;
        notification.closed.connect(() => root.close(notification));
        popups = [...popups, notification];
        // A reload shows again the notifications it found: they have already rung.
        if (!notification.lastGeneration && !notification.hints["suppress-sound"])
            Quickshell.execDetached(["pw-play", sounds + (notification.urgency === NotificationUrgency.Critical ? "dialog-warning.oga" : "message.oga")]);
    }

    // What pictures a notification, as the source of an image: the picture its sender gave, or
    // the icon of its sender. Empty when it has neither.
    function picture(notification): string {
        const given = notification.image || notification.appIcon;
        if (given === "" || given.includes("://") || given.startsWith("/"))
            return given;
        return Quickshell.iconPath(given, true);
    }

    // Takes a notification that closes off the screen and into the history.
    function close(notification) {
        popups = popups.filter(popup => popup !== notification);
        if (notification.transient)
            return;
        if (!historyOpen)
            unseen += 1;
        remember([{
                app: notification.appName,
                // A picture sent as raw data does not outlive its notification.
                icon: picture(notification).startsWith("image://qsimage") ? "" : picture(notification),
                summary: notification.summary,
                body: notification.body,
                critical: notification.urgency === NotificationUrgency.Critical,
                time: Date.now()
            }, ...history]);
    }

    function remember(records) {
        const oldest = Date.now() - historyDays * 86400000;
        history = records.filter(record => record.time >= oldest).slice(0, historyLength);
        file.setText(JSON.stringify(history));
    }

    function dismiss(notification) {
        notification.dismiss();
    }

    function dismissAll() {
        for (const notification of [...popups])
            notification.dismiss();
    }

    // What a click on a notification does: its default action when it has one. Either way it
    // leaves the screen, unless its sender wants it kept after an action.
    function activate(notification) {
        const action = notification.actions.find(candidate => candidate.identifier === "default");
        if (action)
            action.invoke();
        if (!action || !notification.resident)
            notification.dismiss();
    }

    function clearHistory() {
        unseen = 0;
        remember([]);
    }

    NotificationServer {
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: notification => root.receive(notification)
    }

    FileView {
        id: file
        path: Quickshell.statePath("notifications.json")
        printErrors: false
        onLoaded: {
            try {
                root.remember(JSON.parse(text()));
            } catch (e) {
                root.history = [];
            }
        }
    }

    IpcHandler {
        target: "notifications"

        function dismissAll(): void {
            root.dismissAll();
        }

        function toggleHistory(): void {
            root.historyOpen = !root.historyOpen;
        }

        function clearHistory(): void {
            root.clearHistory();
        }
    }
}
