#!/usr/bin/env bash
# The tray's inner padding is the small inset, with a background or without. Upstream gives the row
# the large one (16) while the tray has a background; with the first and the last item already on
# rounded surfaces of their own that read as a gap at both ends of the tray, so the fork keeps the
# small one (8). The padding only feeds the surface's size (the row is centred in it), so the
# size expressions must still use it, or the setting would do nothing.

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TRAY="$REPO_ROOT/shell/modules/bar/components/Tray.qml"

test_the_padding_is_the_small_inset_with_or_without_a_background() {
    assert_file_contains "$TRAY" 'readonly property int padding: Tokens.padding.small' \
        "one inset, not the large one while there is a background"
    assert_not_contains "$(grep -n 'readonly property int padding:' "$TRAY")" 'Tokens.padding.large' \
        "and the large inset is not used for it"
}

test_the_surface_size_still_uses_the_padding() {
    local width height
    width="$(sed -n '/readonly property real nonAnimWidth: {/,/^    }/p' "$TRAY")"
    height="$(sed -n '/readonly property real nonAnimHeight: {/,/^    }/p' "$TRAY")"
    assert_contains "$width" 'layout.implicitWidth + padding * 2' "the width adds the padding at both ends"
    assert_contains "$height" 'layout.implicitHeight + padding * 2' "so does the height of a vertical bar"
}

run_tests
