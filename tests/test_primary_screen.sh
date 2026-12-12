#!/usr/bin/env bash
# suite: fast

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HARNESS="$REPO_ROOT/tests/qml/screen_order/run.qml"
SCREENS="$REPO_ROOT/shell/services/Screens.qml"

test_the_primary_output_is_chosen_from_kscreens_priority() {
    if ! command -v qml6 >/dev/null 2>&1; then
        skip_test "qml6 is not installed"
        return 0
    fi

    local output status
    output="$(QT_QPA_PLATFORM=offscreen qml6 "$HARNESS" 2>&1)"
    status="$?"
    assert_status 0 "$status" "the primary output must follow KScreen's lowest non-zero priority"
    [[ $status -eq 0 ]] || fail_with_output "screen order checks failed" "$output"
}

test_the_primary_screen_is_first() {
    assert_file_contains "$SCREENS" 'ScreenOrder.primaryName(Displays.outputs)' \
        "the shell's main screen must come from KDE's output priority, not wl_output order"
    assert_file_contains "$SCREENS" 'return [list[index], ...list.slice(0, index), ...list.slice(index + 1)];' \
        "the primary screen must be moved to the front of the list"
}

test_a_wake_re_reads_the_output_priorities() {
    assert_file_contains "$REPO_ROOT/shell/services/Displays.qml" \
        'onScreenSignatureChanged: settleTimer.restart()' \
        "a hotplug or wake must re-read the priorities once the outputs settle"
    assert_file_contains "$REPO_ROOT/shell/services/Displays.qml" 'onTriggered: root.refresh()' \
        "the settle timer must ask KScreen for the layout again"
}

test_nothing_reads_the_announcement_order_as_the_primary() {
    assert_file_not_contains "$REPO_ROOT/shell/modules/background/Wallpaper.qml" 'Quickshell.screens[0]' \
        "the wallpaper slideshow should follow the reordered Screens list"
    assert_file_contains "$REPO_ROOT/shell/modules/nexus/Nexus.qml" 'Screens.screens[0] ?? Quickshell.screens[0]' \
        "Nexus should try the primary screen before the raw announcement order"
    assert_file_contains "$REPO_ROOT/shell/modules/nexus/WindowFactory.qml" 'Screens.screens[0] ?? Quickshell.screens[0]' \
        "window placement should try the primary screen first too"
}

run_tests
