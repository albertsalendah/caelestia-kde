#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AUDIO="$REPO_ROOT/shell/services/Audio.qml"
FEDORA_LIST="$REPO_ROOT/installer/distro/fedora/packages.sh"

# On Fedora 44 (Qt 6.11.2) a Qt Multimedia SoundEffect left an idle PipeWire output stream open, and
# switching a Bluetooth headset off deleted a QSocketNotifier from the wrong thread: the shell
# crashed. The fork once destroyed each effect 3 s after its last play (patch 0081). Since upstream
# v3.0.0 the shell plays every sound by running pw-play, so no stream of the shell's own outlives
# a sound, and the lifecycle code is gone. These checks keep it that way.

test_no_sound_is_played_by_a_qt_multimedia_object() {
    local text
    text="$(cat "$AUDIO")"
    assert_not_contains "$text" 'SoundEffect' "nothing in the service holds a Qt Multimedia effect"
    assert_not_contains "$text" 'MediaPlayer' "or a media player"
    assert_not_contains "$text" 'AudioOutput {' "or an audio output"
}

test_every_sound_goes_through_one_function_that_runs_pw_play() {
    local text
    text="$(cat "$AUDIO")"
    assert_eq "1" "$(grep -c '"pw-play"' "$AUDIO")" "pw-play is started in one place"
    assert_contains "$text" 'Quickshell.execDetached(["pw-play", "--volume"' "as a detached child, which ends with its sound"
    assert_contains "$text" '_playAudioFile(' "behind the shared function"
}

test_the_program_that_plays_the_sounds_is_installed() {
    assert_contains "$(cat "$FEDORA_LIST")" 'pipewire-utils' "Fedora's pw-play comes from pipewire-utils"
}

run_tests
