#!/usr/bin/env bash
# suite: fast
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

test_safe_mode_changes_only_session_environment_and_restarts() {
    local temp output
    temp="$(mktemp -d)"
    cat > "$temp/systemctl" <<'MOCK'
#!/bin/bash
printf '%s\n' "$*" >> "$RECOVERY_SYSTEMCTL_LOG"
MOCK
    chmod +x "$temp/systemctl"
    RECOVERY_SYSTEMCTL_LOG="$temp/log" PATH="$temp:$PATH" bash "$ROOT/src/bin/caelestia" safe-mode on >/dev/null
    RECOVERY_SYSTEMCTL_LOG="$temp/log" PATH="$temp:$PATH" bash "$ROOT/src/bin/caelestia" safe-mode off >/dev/null
    output="$(cat "$temp/log")"
    assert_contains "$output" 'set-environment CAELESTIA_SAFE_MODE=1' 'on should set the session flag'
    assert_contains "$output" 'unset-environment CAELESTIA_SAFE_MODE' 'off should remove the session flag'
    assert_contains "$output" 'restart caelestia-shell.service' 'the shell should reload after the flag changes'
    if RECOVERY_SYSTEMCTL_LOG="$temp/log" PATH="$temp:$PATH" bash "$ROOT/src/bin/caelestia" safe-mode invalid >/dev/null 2>&1; then
        fail 'an invalid mode should fail'
    fi
    assert_eq 6 "$(wc -l < "$temp/log")" 'invalid mode should not change the session or restart'
    rm -rf "$temp"
}
run_tests
