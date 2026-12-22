#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANAGER="$REPO_ROOT/shell/services/DockManager.qml"
ITEM="$REPO_ROOT/shell/components/widgets/DockItem.qml"

# A file dragged from another app onto a dock icon must bring that app's window forward after a
# short hover, so it can be dropped into the window (the task manager of Plasma does the same).
# The choice of window runs for real in node; the wiring around it is checked as text. Since
# upstream v2.7.6 the helpers live in the DockManager service and the drop area in DockItem, which
# the bar's dock and the floating dock both use.

target() {
    # target <entry as a JS object> <active address as a JS string>
    local body
    body="$(awk '/function dragTargetAddress\(/ { on = 1 } on { print } on && /^    }$/ { exit }' "$MANAGER" \
        | sed -E '1s/\(tile: var, activeAddr: string\): string \{/(tile, activeAddr) {/')"
    node -e "
        $body
        console.log(JSON.stringify(dragTargetAddress($1, $2)));
    "
}

test_an_app_without_a_window_brings_nothing_forward() {
    assert_eq '""' "$(target '{ toplevels: [] }' "''")" "a pinned app that is not running"
    assert_eq '""' "$(target 'null' "''")" "no entry"
}

test_the_first_window_is_brought_forward() {
    assert_eq '"aa"' "$(target '{ toplevels: [{ address: "aa", focused: false }, { address: "bb", focused: false }] }' "''")" "nothing is in front"
}

test_a_minimised_window_is_brought_back() {
    assert_eq '"aa"' "$(target '{ toplevels: [{ address: "aa", focused: true, minimized: true }] }' "'aa'")" "focused and minimised is not in front"
}

test_nothing_moves_when_a_window_of_the_app_is_in_front() {
    assert_eq '""' "$(target '{ toplevels: [{ address: "aa" }, { address: "bb", focused: true }] }' "''")" "a focused window"
    assert_eq '""' "$(target '{ toplevels: [{ address: "aa" }, { address: "bb" }] }' "'bb'")" "the active address of the compositor"
}

test_the_drop_area_starts_the_hover_timer_only_for_drags_from_outside() {
    local area
    area="$(awk '/id: dropArea/ { on = 1 } on { print } on && /^    }$/ { exit }' "$ITEM")"

    assert_contains "$area" 'const from = drag.source ? drag.source.delegateIndex : undefined;' "a drag from another app has no source: no error, and it is told apart from a reorder"
    assert_contains "$area" 'dragRaiseTimer.restart();' "the hover starts the timer"
    assert_contains "$area" 'interval: 500' "the window waits half a second, so a drag passing over the dock does not flip windows"
    assert_contains "$area" 'if (!containsDrag)
                dragRaiseTimer.stop();' "leaving cancels it (not through onExited: the dock hover relies on that name being unused)"
    assert_contains "$area" 'DockManager.raiseForDrag(root.tile)' "the timer raises through the shared helper"
    assert_contains "$area" 'onDropped: dragRaiseTimer.stop()' "a file dropped on an icon only ends the hover: the dock order is not touched"
}

test_reordering_icons_still_moves_the_model() {
    local area
    area="$(awk '/id: dropArea/ { on = 1 } on { print } on && /^    }$/ { exit }' "$ITEM")"

    assert_contains "$area" 'DockManager.moveTile(root.screenName, from, to, root.sourcePanel);' "the reorder is still there"
}

test_the_raise_goes_through_kwin_when_it_is_the_compositor() {
    local fn
    fn="$(awk '/function raiseForDrag\(/ { on = 1 } on { print } on && /^    }$/ { exit }' "$MANAGER")"

    assert_contains "$fn" 'dragTargetAddress(tile, activeAddr)' "the choice is made by the tested function"
    assert_contains "$fn" 'if (addr !== "")
            Kwin.focusWindow(addr);' "an app with nothing to bring forward is left alone, nothing is focused"
}

run_tests
