#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ICONS="$REPO_ROOT/shell/modules/background/DesktopIcons.qml"

# Only whole rows fit in the desktop area. When the rows kept their nominal height, the leftover
# piled up at the bottom (the lowest widget stopped about 75 px above the bar). Rows are stretched
# like the columns are, until the grid fills the area.

# grid <areaHeight> <nominal row height>: the file's own rows and cellHeight expressions, in node.
grid() {
    local rows cell
    rows="$(sed -n 's/^    readonly property int rows: //p' "$ICONS" | sed 's/;$//' | head -1)"
    cell="$(sed -n 's/^    readonly property real cellHeight: //p' "$ICONS" | sed 's/;$//' | head -1)"
    node -e "
        const gridItem = { areaHeight: $1 };
        const nominalCellHeight = $2;
        const rowsBinding = () => $rows;
        const rows = rowsBinding();
        const cellHeight = (() => $cell)();
        console.log(rows + ' ' + cellHeight + ' ' + rows * cellHeight);
    " 2>&1
}

test_rows_fill_the_area_exactly() {
    command -v node >/dev/null 2>&1 || { skip_test "node is not installed"; return 0; }
    local area
    for area in 700 713 1000 1024 1039 1080 1303; do
        set -- $(grid "$area" 120)
        assert_eq "$area" "$3" "rows x cellHeight equals the area height $area"
    done
}

test_a_cell_is_never_much_taller_than_its_nominal_height() {
    command -v node >/dev/null 2>&1 || { skip_test "node is not installed"; return 0; }
    local area out
    for area in 700 713 1000 1024 1039 1080 1303; do
        out="$(grid "$area" 120)"
        set -- $out
        node -e "process.exit($2 >= 120 && $2 < 120 * (1 + 1 / $1) + 0.001 ? 0 : 1)" || fail "area $area: the rows of $out are not within one nominal cell"
    done
}

test_the_row_count_still_uses_the_nominal_height() {
    assert_contains "$(cat "$ICONS")" 'readonly property int rows: Math.max(1, Math.floor(gridItem.areaHeight / nominalCellHeight))' "how many rows fit is counted with the nominal height"
}

run_tests
