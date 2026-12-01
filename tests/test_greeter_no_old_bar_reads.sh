#!/usr/bin/env bash
# The bar's root is a plain Item with three zone layouts since v2.7.5: it has no `spacing` and its
# children are the layouts, not the widgets. A widget that reads `bar.spacing` or searches
# `bar.children` gets undefined, its width becomes NaN, and a NaN width draws nothing and logs
# nothing: the greeting text was invisible for that reason (0111). Upstream v2.7.6 removed the
# width limit that read them, so the fork takes that; this keeps the old reads from coming back.

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GREETER="$REPO_ROOT/shell/modules/bar/components/Greeter.qml"

test_the_greeter_does_not_read_the_old_bar_structure() {
    assert_eq "0" "$(grep -c -E 'bar\.spacing|bar\.children' "$GREETER" || true)" \
        "no read of a property the v2.7.5 bar does not have"
}

test_the_greeter_width_comes_from_its_own_parts() {
    local block
    block="$(sed -n '/^    implicitWidth: /,/^    implicitHeight: /p' "$GREETER")"
    assert_contains "$block" 'icon.implicitWidth + current.width' "the width is the icon and the text"
    assert_not_contains "$block" 'maxSize' "and has no limit that reads other widgets"
}

run_tests
