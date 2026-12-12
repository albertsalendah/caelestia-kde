pragma Singleton

import QtQuick

/// The drag session belongs to the desktop as a whole, not to one screen: an
/// icon or a widget can be dropped on another monitor, and that monitor's
/// DesktopIcons instance needs to know what is being dragged even though the
/// drag began on a different instance.
QtObject {
    id: root

    /// Keys of the desktop items being dragged. Empty when nothing is in drag.
    property var keys: []
    /// Group the items came from, or "" when they were grabbed from the desktop.
    property string group: ""
    /// Key of the item under the pointer, which anchors the drop.
    property string anchor: ""
    /// Where the anchor was grabbed, relative to its top-left corner.
    property point hotSpot
    /// Screen the drag started on.
    property string screen: ""

    readonly property bool active: keys.length > 0

    function start(keys: var, group: string, anchor: string, hotSpot: point, screen: string): void {
        root.keys = keys;
        root.group = group;
        root.anchor = anchor;
        root.hotSpot = hotSpot;
        root.screen = screen;
    }

    function finish(): void {
        keys = [];
        group = "";
        anchor = "";
        screen = "";
    }
}
