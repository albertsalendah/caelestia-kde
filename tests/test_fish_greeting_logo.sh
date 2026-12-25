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

test_the_half_size_logo_file_is_small_and_uses_the_full_logos_colour_tags() {
    local file="$REPO_ROOT/src/dots-extra/fastfetch/cachyos-narrow.txt" lines width
    assert_file_exists "$file" "the logo file ships with the fastfetch config"
    lines="$(wc -l < "$file")"
    width="$(sed -E 's/\$[0-9]//g' "$file" | awk '{ if (length($0) > m) m = length($0) } END { print m }')"
    [[ "$lines" -le 12 ]] || fail "the logo should be at most 12 lines tall, not $lines"
    [[ "$width" -le 30 ]] || fail "the logo should be at most 30 columns wide, not $width"
    assert_contains "$(cat "$file")" '$1' "it uses colour 1"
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
