#!/usr/bin/env bash
# The shell's terminal setting defaults to Konsole, compiled into its plugin since upstream v3.0.0,
# which is what this install ships. Terminals that need a flag before a command get it from
# Launch.qml; the function that builds the command runs here for real, in node.

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAUNCH="$REPO_ROOT/shell/utils/Launch.qml"
CALC="$REPO_ROOT/shell/modules/launcher/items/CalcItem.qml"
ARCH_LIST="$REPO_ROOT/installer/distro/arch/packages.sh"
GENERAL="$REPO_ROOT/shell/plugin/src/Caelestia/Config/generalconfig.hpp"

# build <terminal as a JS array or null> <command as a JS array>: the real terminalCommandFor.
build() {
    local fn flags
    fn="$(awk '/function terminalCommandFor\(/ { on = 1 } on { print } on && /^    }$/ { exit }' "$LAUNCH" \
        | sed -E '1s/\(command: list<string>, terminalOverride: var\): list<string> \{/(command, terminalOverride) {/')"
    flags="$(awk '/readonly property var terminalExecFlags: \(\{/ { on = 1 } on { print } on && /^        \}\)$/ { exit }' "$LAUNCH" \
        | sed -E '1s/readonly property var terminalExecFlags: /root.terminalExecFlags = /; $s/\)$/)/')"
    node -e "
        const root = { terminalCommand: ['konsole'] };
        $flags;
        $fn
        console.log(JSON.stringify(terminalCommandFor($2, $1)));
    "
}

test_konsole_is_the_compiled_default() {
    assert_contains "$(cat "$GENERAL")" 'terminal, { u"konsole"_s }' "the plugin's default terminal"
}

test_foot_is_no_longer_installed_on_arch() {
    assert_not_contains "$(cat "$ARCH_LIST")" 'foot eza' "the Arch list should not name foot any more"
}

test_terminals_that_need_a_flag_get_it_before_the_command() {
    local launch
    launch="$(cat "$LAUNCH")"

    assert_contains "$launch" '"konsole": ["-e"]' "Konsole needs -e before a command"
    assert_contains "$launch" '"gnome-terminal": ["--"]' "GNOME Terminal needs --"
    assert_contains "$launch" '"wezterm": ["start", "--"]' "WezTerm needs start --"
    assert_not_contains "$launch" '"foot":' "foot runs what follows its name, so it needs no entry"
    assert_not_contains "$launch" '"kitty":' "and neither does kitty"
}

test_the_command_is_built_with_the_flag_the_terminal_needs() {
    assert_eq '["konsole","-e","a","b"]' "$(build "undefined" '["a","b"]')" "the default terminal gets -e"
    assert_eq '["foot","a","b"]' "$(build "['foot']" '["a","b"]')" "foot needs nothing"
    assert_eq '["konsole","-e","a"]' "$(build "['konsole','-e']" '["a"]')" "a setting that already ends with the flag is not given it twice"
    assert_eq '["/usr/bin/wezterm","start","--","a"]' "$(build "['/usr/bin/wezterm']" '["a"]')" "a full path is matched by its name"
    assert_eq '["a"]' "$(build "[]" '["a"]')" "no terminal leaves the command as it is"
}

test_both_places_that_run_a_command_in_a_terminal_use_the_helper() {
    assert_contains "$(cat "$LAUNCH")" 'root.launchInTerminal(entry.command, entry.workingDirectory)' "terminal apps from the launcher go through launchInTerminal"
    assert_contains "$(cat "$LAUNCH")" 'root.wrap(root.terminalCommandFor([`${Quickshell.shellDir}/assets/wrap_term_launch.sh`, ...command]))' "which adds the flag the terminal needs, then the wrapper"
    assert_contains "$(cat "$CALC")" 'Launch.terminalCommandFor(["sh", "-c", '"'"'exec qalc -i "$1"'"'"', "--", root.math])' "and the calculator, which needs no particular login shell"
    assert_not_contains "$(cat "$CALC")" '[...GlobalConfig.general.apps.terminal' "which must not build the command by hand"
}

run_tests
