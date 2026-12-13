#!/usr/bin/env bash
# The fork's "pinned" popout went with its clipboard popout when upstream's own clipboard panel was
# taken (v2.8.0). A condition that still reads it evaluates to undefined; in a bool binding such as
# the focus grab's `active` that is an assignment error, the binding keeps its last value, the grab
# stays on after the popout closed and the full-screen layer takes every click.

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

test_nothing_reads_a_popout_pinned_property() {
    local hits
    hits="$(grep -rn --include='*.qml' --include='*.js' -E 'popouts\.pinned|Wrapper\.pinned' "$REPO_ROOT/shell" || true)"
    assert_eq "" "$hits" "no QML reads popouts.pinned, which no longer exists"
}

test_the_popout_wrapper_defines_no_pinned_property() {
    assert_file_not_contains "$REPO_ROOT/shell/modules/bar/popouts/Wrapper.qml" 'property bool pinned' \
        "the wrapper is upstream's again: a pinned property would be dead code"
}

test_the_focus_grab_condition_ends_with_a_boolean_term() {
    local line
    line="$(grep -n 'property bool active:' "$REPO_ROOT/shell/modules/drawers/ContentWindow.qml" | head -1)"
    assert_contains "$line" 'TrayRegistry.isTrayPopout' "the focus grab's active condition is the one under test"
    assert_not_contains "$line" 'pinned' "and it names no pinned popout"
}

run_tests
