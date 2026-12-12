#!/usr/bin/env bash
# suite: fast

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HARNESS="$REPO_ROOT/tests/qml/clipboard_filter/run.qml"
VISIBILITIES="$REPO_ROOT/shell/services/Visibilities.qml"
SHORTCUTS="$REPO_ROOT/shell/modules/Shortcuts.qml"
POPOUTS="$REPO_ROOT/shell/modules/bar/popouts/Content.qml"
CONTENT="$REPO_ROOT/shell/modules/clipboard/Content.qml"

test_the_filter_matches_previews_case_insensitively() {
    if ! command -v qml6 >/dev/null 2>&1; then
        skip_test "qml6 is not installed"
        return 0
    fi

    local output status
    output="$(QT_QPA_PLATFORM=offscreen qml6 "$HARNESS" 2>&1)"
    status="$?"
    assert_status 0 "$status" "the clipboard filter must match previews case-insensitively"
    [[ $status -eq 0 ]] || fail_with_output "clipboard filter checks failed" "$output"
}

test_meta_v_opens_the_clipboard_panel_without_the_launcher_search() {
    assert_file_contains "$SHORTCUTS" 'onPressed: Visibilities.toggleClipboard()' \
        "the clipboard shortcut must toggle the configured clipboard target"
    assert_file_contains "$VISIBILITIES" 'function toggleClipboard(): void {' \
        "the shortcut needs a toggle that routes to bar popout or launcher"
    assert_file_contains "$VISIBILITIES" 'GlobalConfig.utilities.clipboardTarget' \
        "toggleClipboard must respect the default clipboard target setting"
    assert_file_contains "$CONTENT" 'Clipboard.getSortedItems()' \
        "the popout must show the same entries as the launcher's clipboard mode"
    assert_file_contains "$CONTENT" 'Keys.onEscapePressed: root.close()' \
        "Escape must close the popout"
    assert_file_contains "$POPOUTS" 'name: "clipboard"' \
        "the bar popouts must host the clipboard popout"
}

test_clearing_the_history_respects_the_confirmation_setting() {
    assert_file_contains "$CONTENT" 'GlobalConfig.launcher.confirmClearClipboard' \
        "clearing from the popout must honour the existing confirmation setting"
    assert_file_contains "$CONTENT" 'Clipboard.clearHistory()' \
        "the popout must clear through the clipboard service"
}

run_tests
