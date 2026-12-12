#!/usr/bin/env bash
# suite: fast

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HARNESS="$REPO_ROOT/tests/qml/filedialog_places/run.qml"
SIDEBAR="$REPO_ROOT/shell/components/filedialog/Sidebar.qml"
CONTENTS="$REPO_ROOT/shell/components/filedialog/FolderContents.qml"

test_sidebar_pins_resolve_localised_xdg_names() {
    if ! command -v qml6 >/dev/null 2>&1; then
        skip_test "qml6 is not installed"
        return 0
    fi

    local output status
    output="$(QT_QPA_PLATFORM=offscreen qml6 "$HARNESS" 2>&1)"
    status="$?"
    assert_status 0 "$status" "XDG user dir names must resolve to the localised folder under home"
    [[ $status -eq 0 ]] || fail_with_output "XDG user dir checks failed" "$output"
}

test_sidebar_no_longer_hardcodes_english_only_pins() {
    assert_file_contains "$SIDEBAR" 'StandardPaths.DownloadLocation' \
        "the downloads pin must come from the XDG user dirs"
    assert_file_contains "$SIDEBAR" 'StandardPaths.PicturesLocation' \
        "the pictures pin must come from the XDG user dirs"
    assert_file_contains "$SIDEBAR" 'UserDirs.nameForPath(' \
        "the pin name must be the real folder basename"
    assert_file_not_contains "$SIDEBAR" 'model: ["Home", "Downloads"' \
        "the sidebar must not be a fixed list of English folder names"
}

test_folder_grid_maps_localised_names_to_icons() {
    assert_file_contains "$CONTENTS" 'StandardPaths.DesktopLocation' \
        "the home grid must recognise the localised desktop folder"
    assert_file_contains "$CONTENTS" 'StandardPaths.PicturesLocation' \
        "the home grid must recognise the localised pictures folder"
    assert_file_contains "$CONTENTS" 'folderIcons[xdgName] = xdgLocations[i][1];' \
        "localised folder names must map to their freedesktop icon"
}

run_tests
