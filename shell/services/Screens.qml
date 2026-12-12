pragma Singleton

import Quickshell
import Caelestia.Config
import "screenorder.js" as ScreenOrder

Singleton {
    id: root

    readonly property list<ShellScreen> enabledScreens: Quickshell.screens.filter(s => GlobalConfig.forScreen(s.name).enabled)

    /// KWin announces its outputs in connector order, which is neither KDE's primary
    /// order nor stable across sleep and hotplug. KScreen carries the real order, so the
    /// primary output goes first and everything that reads `screens[0]` follows Plasma.
    readonly property string primaryName: ScreenOrder.primaryName(Displays.outputs)

    readonly property list<ShellScreen> screens: {
        const list = root.enabledScreens;
        if (!root.primaryName)
            return list;

        const index = list.findIndex(s => s.name === root.primaryName);
        if (index <= 0)
            return list;

        return [list[index], ...list.slice(0, index), ...list.slice(index + 1)];
    }

    function isExcluded(screen: ShellScreen): bool {
        return !GlobalConfig.forScreen(screen.name).enabled;
    }
}
