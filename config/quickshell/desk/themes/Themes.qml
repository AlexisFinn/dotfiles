pragma Singleton

import QtQuick
import Quickshell
import qs.core
import qs.themes.plain as Plain
import qs.themes.rune as Rune
import qs.themes.torii as Torii
import qs.themes.lofi as Lofi
import qs.themes.nature as Nature
import qs.themes.steam as Steam
import qs.themes.kanagawa as Kanagawa
import qs.themes.hisoka as Hisoka
import qs.themes.neon as Neon
import qs.themes.celestial as Celestial
import qs.themes.jellyfish as Jellyfish
import qs.themes.venom as Venom
import qs.themes.watchtower as Watchtower

// The themes, by name. Each one gives parts, which the surfaces load with `part()`:
//   bar           what a bar shows; its implicit height sets the thickness of the bar
//   launcher      what stands in the middle of the launcher window
//   notification  one notification on screen; it is handed the notification to show
//   history       the panel that lists the closed notifications
//   osd           the on-screen display
//   polkit        the password dialog of the polkit agent
//   preview       the image of the selected launcher row, shown beside the launcher
// A theme may also set `launcherEntry`: its launcher then comes in as `shown` goes from 0 to 1,
// and goes out the same way on closing.
//   "emerge"  it stands against the bottom edge of the screen and is handed `shown`, to move
//             what it wants
//   "unfold"  it stands in the middle of the screen and is handed `shown`, to move what it wants
// Without it, the launcher stands in the middle of the screen and opens at once. A launcher that
// comes in may say how long the way takes, with `openDuration` and `closeDuration`.
// A theme may give `launcherFrame` too: what the launcher window shows about the edges of the
// screen, behind the launcher. It is handed `shown` as well.
// A theme must give the first two. For the others, the plain part serves a theme that has none
// of its own. The bell of the notifications belongs to the bar of each theme.
// A new theme is a directory beside this file, added here.
Singleton {
    readonly property var all: ({
            rune: {
                bar: runeBar,
                launcher: runeLauncher,
                launcherEntry: "emerge",
                launcherFrame: runeLauncherFrame,
                notification: runeNotification,
                history: runeHistory,
                osd: runeOsd,
                polkit: runePolkit
            },
            torii: {
                bar: toriiBar,
                launcher: toriiLauncher,
                launcherEntry: "emerge",
                launcherFrame: toriiLauncherFrame,
                notification: toriiNotification,
                history: toriiHistory,
                osd: toriiOsd,
                polkit: toriiPolkit
            },
            lofi: {
                bar: lofiBar,
                launcher: lofiLauncher,
                launcherEntry: "unfold",
                notification: lofiNotification,
                history: lofiHistory,
                osd: lofiOsd,
                polkit: lofiPolkit
            },
            nature: {
                bar: natureBar,
                launcher: natureLauncher,
                launcherEntry: "emerge",
                notification: natureNotification,
                history: natureHistory,
                osd: natureOsd,
                polkit: naturePolkit
            },
            steam: {
                bar: steamBar,
                launcher: steamLauncher,
                launcherEntry: "unfold",
                notification: steamNotification,
                history: steamHistory,
                osd: steamOsd,
                polkit: steamPolkit
            },
            kanagawa: {
                bar: kanagawaBar,
                launcher: kanagawaLauncher,
                launcherEntry: "emerge",
                notification: kanagawaNotification,
                history: kanagawaHistory,
                osd: kanagawaOsd,
                polkit: kanagawaPolkit
            },
            hisoka: {
                bar: hisokaBar,
                launcher: hisokaLauncher,
                launcherEntry: "unfold",
                notification: hisokaNotification,
                history: hisokaHistory,
                osd: hisokaOsd,
                polkit: hisokaPolkit
            },
            neon: {
                bar: neonBar,
                launcher: neonLauncher,
                launcherEntry: "emerge",
                notification: neonNotification,
                history: neonHistory,
                osd: neonOsd,
                polkit: neonPolkit
            },
            celestial: {
                bar: celestialBar,
                launcher: celestialLauncher,
                launcherEntry: "unfold",
                notification: celestialNotification,
                history: celestialHistory,
                osd: celestialOsd,
                polkit: celestialPolkit
            },
            jellyfish: {
                bar: jellyfishBar,
                launcher: jellyfishLauncher,
                launcherEntry: "unfold",
                notification: jellyfishNotification,
                history: jellyfishHistory,
                osd: jellyfishOsd,
                polkit: jellyfishPolkit
            },
            venom: {
                bar: venomBar,
                launcher: venomLauncher,
                launcherEntry: "unfold",
                notification: venomNotification,
                history: venomHistory,
                osd: venomOsd,
                polkit: venomPolkit
            },
            watchtower: {
                bar: watchtowerBar,
                launcher: watchtowerLauncher,
                launcherEntry: "emerge",
                launcherFrame: watchtowerLauncherFrame,
                notification: watchtowerNotification,
                history: watchtowerHistory,
                osd: watchtowerOsd,
                polkit: watchtowerPolkit
            }
        })

    readonly property var plain: ({
            notification: plainNotification,
            history: plainHistory,
            osd: plainOsd,
            polkit: plainPolkit,
            preview: plainPreview
        })

    readonly property var names: Object.keys(all)

    // The chosen theme, or the first one when the choice names none of them.
    readonly property string name: names.includes(Settings.theme) ? Settings.theme : names[0]
    readonly property var current: all[name]

    function part(kind: string): Component {
        return current[kind] ?? plain[kind];
    }

    function choose(wanted: string): bool {
        if (!names.includes(wanted))
            return false;
        Settings.theme = wanted;
        return true;
    }

    Component {
        id: runeBar
        Rune.Bar {}
    }

    Component {
        id: runeLauncher
        Rune.LauncherView {}
    }

    Component {
        id: runeLauncherFrame
        Rune.LauncherFrame {}
    }

    Component {
        id: runeNotification
        Rune.NotificationCard {}
    }

    Component {
        id: runeHistory
        Rune.HistoryView {}
    }

    Component {
        id: runeOsd
        Rune.OsdView {}
    }

    Component {
        id: runePolkit
        Rune.PolkitView {}
    }

    Component {
        id: toriiBar
        Torii.Bar {}
    }

    Component {
        id: toriiLauncher
        Torii.LauncherView {}
    }

    Component {
        id: toriiLauncherFrame
        Torii.LauncherFrame {}
    }

    Component {
        id: toriiNotification
        Torii.NotificationCard {}
    }

    Component {
        id: toriiHistory
        Torii.HistoryView {}
    }

    Component {
        id: toriiOsd
        Torii.OsdView {}
    }

    Component {
        id: toriiPolkit
        Torii.PolkitView {}
    }

    Component {
        id: lofiBar
        Lofi.Bar {}
    }

    Component {
        id: lofiLauncher
        Lofi.LauncherView {}
    }

    Component {
        id: lofiNotification
        Lofi.NotificationCard {}
    }

    Component {
        id: lofiHistory
        Lofi.HistoryView {}
    }

    Component {
        id: lofiOsd
        Lofi.OsdView {}
    }

    Component {
        id: lofiPolkit
        Lofi.PolkitView {}
    }

    Component {
        id: natureBar
        Nature.Bar {}
    }

    Component {
        id: natureLauncher
        Nature.LauncherView {}
    }

    Component {
        id: natureNotification
        Nature.NotificationCard {}
    }

    Component {
        id: natureHistory
        Nature.HistoryView {}
    }

    Component {
        id: natureOsd
        Nature.OsdView {}
    }

    Component {
        id: naturePolkit
        Nature.PolkitView {}
    }

    Component {
        id: steamBar
        Steam.Bar {}
    }

    Component {
        id: steamLauncher
        Steam.LauncherView {}
    }

    Component {
        id: steamNotification
        Steam.NotificationCard {}
    }

    Component {
        id: steamHistory
        Steam.HistoryView {}
    }

    Component {
        id: steamOsd
        Steam.OsdView {}
    }

    Component {
        id: steamPolkit
        Steam.PolkitView {}
    }

    Component {
        id: kanagawaBar
        Kanagawa.Bar {}
    }

    Component {
        id: kanagawaLauncher
        Kanagawa.LauncherView {}
    }

    Component {
        id: kanagawaNotification
        Kanagawa.NotificationCard {}
    }

    Component {
        id: kanagawaHistory
        Kanagawa.HistoryView {}
    }

    Component {
        id: kanagawaOsd
        Kanagawa.OsdView {}
    }

    Component {
        id: kanagawaPolkit
        Kanagawa.PolkitView {}
    }

    Component {
        id: hisokaBar
        Hisoka.Bar {}
    }

    Component {
        id: hisokaLauncher
        Hisoka.LauncherView {}
    }

    Component {
        id: hisokaNotification
        Hisoka.NotificationCard {}
    }

    Component {
        id: hisokaHistory
        Hisoka.HistoryView {}
    }

    Component {
        id: hisokaOsd
        Hisoka.OsdView {}
    }

    Component {
        id: hisokaPolkit
        Hisoka.PolkitView {}
    }

    Component {
        id: neonBar
        Neon.Bar {}
    }

    Component {
        id: neonLauncher
        Neon.LauncherView {}
    }

    Component {
        id: neonNotification
        Neon.NotificationCard {}
    }

    Component {
        id: neonHistory
        Neon.HistoryView {}
    }

    Component {
        id: neonOsd
        Neon.OsdView {}
    }

    Component {
        id: neonPolkit
        Neon.PolkitView {}
    }

    Component {
        id: celestialBar
        Celestial.Bar {}
    }

    Component {
        id: celestialLauncher
        Celestial.LauncherView {}
    }

    Component {
        id: celestialNotification
        Celestial.NotificationCard {}
    }

    Component {
        id: celestialHistory
        Celestial.HistoryView {}
    }

    Component {
        id: celestialOsd
        Celestial.OsdView {}
    }

    Component {
        id: celestialPolkit
        Celestial.PolkitView {}
    }

    Component {
        id: jellyfishBar
        Jellyfish.Bar {}
    }

    Component {
        id: jellyfishLauncher
        Jellyfish.LauncherView {}
    }

    Component {
        id: jellyfishNotification
        Jellyfish.NotificationCard {}
    }

    Component {
        id: jellyfishHistory
        Jellyfish.HistoryView {}
    }

    Component {
        id: jellyfishOsd
        Jellyfish.OsdView {}
    }

    Component {
        id: jellyfishPolkit
        Jellyfish.PolkitView {}
    }

    Component {
        id: venomBar
        Venom.Bar {}
    }

    Component {
        id: venomLauncher
        Venom.LauncherView {}
    }

    Component {
        id: venomNotification
        Venom.NotificationCard {}
    }

    Component {
        id: venomHistory
        Venom.HistoryView {}
    }

    Component {
        id: venomOsd
        Venom.OsdView {}
    }

    Component {
        id: venomPolkit
        Venom.PolkitView {}
    }

    Component {
        id: watchtowerBar
        Watchtower.Bar {}
    }

    Component {
        id: watchtowerLauncher
        Watchtower.LauncherView {}
    }

    Component {
        id: watchtowerLauncherFrame
        Watchtower.LauncherFrame {}
    }

    Component {
        id: watchtowerNotification
        Watchtower.NotificationCard {}
    }

    Component {
        id: watchtowerHistory
        Watchtower.HistoryView {}
    }

    Component {
        id: watchtowerOsd
        Watchtower.OsdView {}
    }

    Component {
        id: watchtowerPolkit
        Watchtower.PolkitView {}
    }

    Component {
        id: plainNotification
        Plain.NotificationCard {}
    }

    Component {
        id: plainHistory
        Plain.HistoryView {}
    }

    Component {
        id: plainOsd
        Plain.OsdView {}
    }

    Component {
        id: plainPolkit
        Plain.PolkitView {}
    }

    Component {
        id: plainPreview
        Plain.PreviewView {}
    }
}
