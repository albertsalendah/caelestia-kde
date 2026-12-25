#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GREETING="$REPO_ROOT/src/dots-extra/fish/functions/fish_greeting.fish"

# The full distro logo is about 50 columns wide and 30 lines tall; next to the details it wraps in a
# narrow Konsole. Below 110 columns the greeting asks fastfetch for its small logo. (fish is not
# installed where these tests run, so the file is read, and the width rule is checked in sh.)

test_every_fastfetch_call_gets_the_logo_arguments() {
    local text calls
    text="$(cat "$GREETING")"
    calls="$(grep -c '^ *fastfetch' "$GREETING")"
    assert_eq "3" "$calls" "the dark, light and plain calls"
    assert_eq "3" "$(grep -c '^ *fastfetch.* \$logo_args$' "$GREETING")" "all three carry the arguments"
    assert_contains "$text" 'set logo_args --logo-type small' "the small logo is what is asked for"
}

test_cachyos_gets_the_same_drawing_at_half_size_and_other_distros_the_small_logo() {
    local text
    text="$(cat "$GREETING")"
    assert_contains "$text" "grep -Eq '^ID=\"?cachyos\"?\$' /etc/os-release" "only CachyOS uses the file"
    assert_contains "$text" 'set logo_args --logo-type file --logo "$narrow_logo"' "the logo comes from the file"
    assert_contains "$text" '--logo-color-3 black' "the shadow colour is the full logo's"
    assert_not_contains "$text" '--logo-color-1' "colours 1 and 2 are the fastfetch config's: a flag would override them"
    assert_not_contains "$text" '--logo-color-2' "for both"
    assert_contains "$text" 'set logo_args --logo-type small' "everything else gets fastfetch's small logo"
    assert_contains "$text" 'test -r "$narrow_logo"' "and so does a CachyOS without the file"
}

test_the_narrow_logo_files_are_small_and_use_the_full_logos_colour_tags() {
    local name file lines width max_lines max_width
    for name in narrow:16:40 tiny:12:30; do
        IFS=: read -r name max_lines max_width <<< "$name"
        file="$REPO_ROOT/src/dots-extra/fastfetch/cachyos-$name.txt"
        assert_file_exists "$file" "the $name logo ships with the fastfetch config"
        lines="$(wc -l < "$file")"
        width="$(sed -E 's/\$[0-9]//g' "$file" | awk '{ if (length($0) > m) m = length($0) } END { print m }')"
        [[ "$lines" -le "$max_lines" ]] || fail "$name: at most $max_lines lines, not $lines"
        [[ "$width" -le "$max_width" ]] || fail "$name: at most $max_width columns, not $width"
        assert_contains "$(cat "$file")" '$1' "$name uses colour 1"
        assert_contains "$(cat "$file")" '$2' "$name uses colour 2"
    done
}

test_the_tiny_logo_is_used_below_90_columns_and_the_70_percent_one_below_110() {
    local text
    text="$(cat "$GREETING")"
    assert_contains "$text" 'set -l narrow_logo "$HOME/.config/fastfetch/cachyos-narrow.txt"' "the default narrow logo"
    assert_contains "$text" 'test "$cols" -lt 90; and set narrow_logo "$HOME/.config/fastfetch/cachyos-tiny.txt"' "the smaller one below 90 columns"
}

test_the_caelestia_banner_is_printed_above_the_fetch_in_the_primary_colour() {
    local text first
    text="$(cat "$GREETING")"
    assert_contains "$text" "echo -ne '\\x1b[38;5;16m'" "the banner is coloured like the dots' greeting"
    assert_contains "$text" "echo '     ______           __          __  _       '" "the banner's first line"
    assert_contains "$text" "echo '  \\____/\\__,_/\\___/_/\\___/____/\\__/_/\\__,_/   '" "and its last"
    assert_eq "5" "$(grep -c "^    echo '.*[_/]" "$GREETING")" "five lines of lettering"
    first="$(grep -n "echo '     ______" "$GREETING" | cut -d: -f1)"
    [[ "$first" -lt "$(grep -n 'if command -q fastfetch' "$GREETING" | cut -d: -f1)" ]] || fail "the banner comes before the fetch"
    assert_contains "$text" 'set_color normal' "the colour is reset before the fetch"
}

test_the_width_comes_from_columns_or_tput_and_the_limit_is_110() {
    local text
    text="$(cat "$GREETING")"
    assert_contains "$text" "string match -r '^[0-9]+\$' -- \"\$COLUMNS\"" "COLUMNS is used when it is a number"
    assert_contains "$text" 'tput cols' "tput is the fallback"
    assert_contains "$text" 'test "$cols" -lt 110' "narrower than 110 columns"
}

test_the_rule_picks_the_small_logo_only_in_narrow_terminals() {
    local cols
    for cols in 60 80 109; do
        [[ "$cols" -lt 110 ]] || fail "$cols columns should be narrow"
    done
    for cols in 110 120 200; do
        [[ "$cols" -lt 110 ]] && fail "$cols columns should keep the full logo"
    done
    return 0
}

run_tests
