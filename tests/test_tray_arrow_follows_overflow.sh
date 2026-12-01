#!/usr/bin/env bash
set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TRAY="$REPO_ROOT/shell/modules/bar/components/Tray.qml"
TRAY_PAGE="$REPO_ROOT/shell/modules/nexus/pages/panels/taskbar/BarTray.qml"

test_the_arrow_is_shown_only_while_the_box_holds_something() {
    # Upstream v2.7.6 hides the chevron while the overflow box is empty. That covers what the fork's
    # own rule did (Compact off keeps every icon on the bar, so nothing ever goes into the box), and
    # it also hides the chevron when Compact is on and nothing has overflowed.
    assert_file_contains "$TRAY" 'readonly property bool showArrow: root.hasOverflow' \
        "the chevron needs something in the box"
    assert_file_contains "$TRAY" 'TrayRegistry.overflowCount > 0' \
        "icons that overflowed count"
    assert_file_contains "$TRAY_PAGE" 'Every icon stays on the bar while Compact is off' \
        "the Tray page still says why the chevron is not needed"
}

test_everything_that_reads_the_arrow_copes_without_it() {
    # The size, the box's anchor and the hover routing all ask the loader for its item, which is
    # null while the chevron is off.
    assert_contains "$(sed -n '/function arrowHit/,/^    }/p' "$TRAY")" 'if (!item)
            return false;' "the hover routing treats a missing chevron as a miss"
    assert_contains "$(sed -n '/function anchor()/,/^    }/p' "$TRAY")" 'if (expandIcon.item) {' \
        "the box hangs from the tray when there is no chevron"
    assert_contains "$(cat "$TRAY")" 'readonly property real arrowSize: root.showArrow && expandIcon.item ?' \
        "a missing chevron takes no room on the bar"
}

run_tests
