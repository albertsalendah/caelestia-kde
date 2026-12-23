#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STEP="$REPO_ROOT/scripts/08-build-shell.sh"

# The installer builds from a root-owned copy of the repository in /tmp, where shell/build is a link
# to the real build folder. A build folder with an old toolchain stamp has to be emptied through
# the link: removing the link fails for the user ("rm: cannot remove 'build': Operation not
# permitted") and the whole step with it.

# prepare <dir>: the real prepare_build_dir, with stand-ins for the stamp helpers.
prepare() {
    local fn
    fn="$(awk '/^prepare_build_dir\(\) \{/ { on = 1 } on { print } on && /^}$/ { exit }' "$STEP")"
    (
        caelestia_toolchain_stamp() { printf 'cmake:4.4\nqt6core:6.12\n'; }
        caelestia_normalise_stamp() { cat; }
        eval "$fn"
        prepare_build_dir "$1"
    )
}

test_a_build_folder_reached_through_a_link_is_emptied_and_the_link_stays() {
    local tmp
    tmp="$(new_tmpdir)"
    mkdir -p "$tmp/real/_deps"
    : > "$tmp/real/CMakeCache.txt"
    : > "$tmp/real/_deps/old"
    printf 'cmake:3.0\n' > "$tmp/real/.caelestia_toolchain_stamp"
    ln -s "$tmp/real" "$tmp/build"

    prepare "$tmp/build"

    assert_status 0 $? "preparing the folder succeeds"
    [[ -L "$tmp/build" ]] || fail "the link must still be a link"
    assert_file_missing "$tmp/real/CMakeCache.txt" "the old cache is gone"
    assert_file_missing "$tmp/real/_deps/old" "and the old dependencies"
    assert_eq "cmake:4.4
qt6core:6.12" "$(cat "$tmp/real/.caelestia_toolchain_stamp")" "a fresh stamp is written through the link"
}

test_a_plain_build_folder_is_still_recreated() {
    local tmp
    tmp="$(new_tmpdir)"
    mkdir -p "$tmp/build"
    : > "$tmp/build/CMakeCache.txt"
    printf 'cmake:3.0\n' > "$tmp/build/.caelestia_toolchain_stamp"

    prepare "$tmp/build"

    assert_status 0 $? "preparing the folder succeeds"
    assert_file_missing "$tmp/build/CMakeCache.txt" "the old cache is gone"
    assert_file_exists "$tmp/build/.caelestia_toolchain_stamp" "a new stamp exists"
}

test_a_matching_stamp_keeps_the_build_folder() {
    local tmp
    tmp="$(new_tmpdir)"
    mkdir -p "$tmp/build"
    : > "$tmp/build/CMakeCache.txt"
    printf 'cmake:4.4\nqt6core:6.12\n' > "$tmp/build/.caelestia_toolchain_stamp"

    prepare "$tmp/build"

    assert_file_exists "$tmp/build/CMakeCache.txt" "an up-to-date build tree is reused"
}

run_tests
