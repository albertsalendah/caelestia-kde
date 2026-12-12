#!/usr/bin/env bash
# suite: isolated

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HARNESS="$REPO_ROOT/tests/qml/sddm_keys/run.qml"
MAIN="$REPO_ROOT/src/sddm/themes/mini/Main.qml"

test_control_keys_do_not_become_password_characters() {
    if ! command -v qml6 >/dev/null 2>&1; then
        skip_test "qml6 is not installed"
        return 0
    fi

    local output status
    output="$(QT_QPA_PLATFORM=offscreen qml6 "$HARNESS" 2>&1)"
    status="$?"
    assert_status 0 "$status" "Enter, Tab and Escape must not count as typed password text"
    [[ $status -eq 0 ]] || fail_with_output "key input checks failed" "$output"
}

test_the_welcome_key_uses_the_filter() {
    # The first key only seeds the password buffer; if it is Enter or Escape the
    # display wake key leaves a character in the field otherwise.
    assert_file_contains "$MAIN" 'root.buffer = KeyInput.firstInputText(event.text);' \
        "the first key should only seed the buffer with printable text"
    assert_file_contains "$MAIN" 'if (KeyInput.isPrintable(event.text)) {' \
        "later keys should not append control characters either"
}

run_tests
