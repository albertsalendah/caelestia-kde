#!/usr/bin/env bash
# The updater offers a logout after it rebuilt the shell. Upstream v2.8.0 runs
# `qdbus6 org.kde.Shutdown ... logout`, a service the Caelestia session does not have ("Service
# 'org.kde.Shutdown' does not exist": answering y did nothing). In the session the logout is the
# one every other button uses: stop graphical-session.target, a moment later so the updater can
# still write its result.

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILES=("src/bin/caelestia-update" "update.sh")

# run_logout FILE MARKER(yes|no) [CMD]: runs the file's own log_out_now with recording stubs.
run_logout() {
    local file="$1" marker="$2" cmd="${3:-}" root
    root="$(new_tmpdir)"; mkdir -p "$root/bin" "$root/run"
    recording_stub "$root/bin" qdbus6 "$root/calls.log"
    recording_stub "$root/bin" systemd-run "$root/calls.log"
    [[ "$marker" == "yes" ]] && : > "$root/run/caelestia-session-active"
    (
        PATH="$root/bin:$PATH"
        export XDG_RUNTIME_DIR="$root/run"
        [[ -n "$cmd" ]] && export CAELESTIA_LOGOUT_CMD="$cmd"
        eval "$(extract_function "$REPO_ROOT/$file" log_out_now)"
        log_out_now
    ) > /dev/null 2>&1
    CALLS="$(cat "$root/calls.log" 2>/dev/null || true)"
    rm -rf "$root"
}

test_in_the_caelestia_session_the_session_target_is_stopped() {
    local file
    for file in "${FILES[@]}"; do
        run_logout "$file" yes
        assert_eq "systemd-run --user --quiet --on-active=2 systemctl --user stop graphical-session.target" "$CALLS" \
            "$file stops the session target through the user manager, a moment later"
    done
}

test_the_kde_logout_is_not_asked_in_the_caelestia_session() {
    local file
    for file in "${FILES[@]}"; do
        run_logout "$file" yes
        assert_not_contains "$CALLS" "qdbus6" "$file must not ask org.kde.Shutdown where it does not exist"
    done
}

test_elsewhere_the_kde_logout_is_used() {
    local file
    for file in "${FILES[@]}"; do
        run_logout "$file" no
        assert_eq "qdbus6 org.kde.Shutdown /Shutdown org.kde.Shutdown.logout" "$CALLS" \
            "$file keeps KDE's own logout in a Plasma session"
    done
}

test_a_logout_command_set_by_the_caller_wins() {
    local file
    for file in "${FILES[@]}"; do
        run_logout "$file" yes "echo custom >> \"\$XDG_RUNTIME_DIR/../calls.log\""
        assert_contains "$CALLS" "custom" "$file runs the caller's command"
        assert_not_contains "$CALLS" "systemd-run" "$file does not also stop the session itself"
    done
}

run_tests
