#!/usr/bin/env bash
# The pairing agent of the session (shell/plugin/src/Caelestia/Services/bluetoothagent.cpp). Without
# any agent BlueZ refuses a device that needs a passkey confirmed ("No agent available for request
# type 2"; KDE's agent lives in kded6, which this session does not run). The real class is compiled
# into a small program and driven over a private D-Bus by a fake BlueZ (tests/cpp/bluetooth_agent).
# Skips without g++, moc, Qt D-Bus headers, dbus-daemon, or python3 with dbus-next.

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO_ROOT/shell/plugin/src/Caelestia/Services"
DIR="$REPO_ROOT/tests/cpp/bluetooth_agent"

find_moc() {
    local c
    for c in "$(pkg-config --variable=libexecdir Qt6Core 2>/dev/null)/moc" /usr/lib/qt6/libexec/moc /usr/lib64/qt6/libexec/moc \
        /usr/libexec/qt6/moc /usr/lib/qt6/bin/moc; do
        [[ -x "$c" ]] && { echo "$c"; return 0; }
    done
    return 1
}

can_build() {
    command -v g++ >/dev/null && command -v pkg-config >/dev/null && command -v dbus-daemon >/dev/null \
        && pkg-config --exists Qt6DBus Qt6Qml && find_moc >/dev/null && python3 -c 'import dbus_next' 2>/dev/null
}

build_harness() {
    local out="$1" moc flags
    moc="$(find_moc)"
    flags="$(pkg-config --cflags Qt6DBus Qt6Qml Qt6Core) -I$SRC"
    "$moc" $flags "$SRC/bluetoothagent.hpp" -o "$out/moc.cpp" || return 1
    g++ -std=c++20 -fPIC -O0 -Wall -Wextra -Werror $flags -c "$SRC/bluetoothagent.cpp" -o "$out/agent.o" || return 1
    g++ -std=c++20 -fPIC -O0 $flags -c "$out/moc.cpp" -o "$out/moc.o" || return 1
    g++ -std=c++20 -fPIC -O0 $flags -c "$DIR/harness.cpp" -o "$out/harness.o" || return 1
    g++ -o "$out/harness" "$out/harness.o" "$out/agent.o" "$out/moc.o" $(pkg-config --libs Qt6DBus Qt6Core)
}

test_the_agent_answers_bluez_like_a_pairing_agent() {
    if ! can_build; then
        skip_test "needs g++, moc, Qt6 DBus and Qml headers, dbus-daemon and python3 dbus-next"
        return 0
    fi
    local tmp out status
    tmp="$(new_tmpdir)"
    if ! build_harness "$tmp" > "$tmp/build.log" 2>&1; then
        fail "the agent and its harness build without warnings" "$(tail -5 "$tmp/build.log")"
        return 0
    fi
    out="$(timeout 120 python3 "$DIR/run.py" "$tmp/harness" 2>&1)"
    status=$?
    assert_eq "0" "$status" "every check of the agent against a fake BlueZ passes"
    assert_contains "$out" "all passed" "the run says so"
    assert_not_contains "$out" "FAIL:" "no check failed: $(grep 'FAIL:' <<< "$out" | head -3)"
}

test_the_agent_is_part_of_the_services_plugin() {
    assert_file_contains "$SRC/CMakeLists.txt" 'bluetoothagent.cpp' "the plugin builds the agent"
    assert_file_contains "$SRC/CMakeLists.txt" 'bluetoothagent.hpp' "and its header"
    assert_file_contains "$SRC/bluetoothagent.hpp" 'QML_SINGLETON' "QML reaches it as a singleton of Caelestia.Services"
    assert_file_contains "$SRC/bluetoothagent.cpp" 'agentCapability = "DisplayYesNo"' "it can show a code and ask yes or no"
}

run_tests
