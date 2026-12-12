#!/usr/bin/env bash
# suite: fast

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLAYERS="$REPO_ROOT/shell/services/Players.qml"
LOCK_UI="$REPO_ROOT/src/kde/shells/caelestia.desktop/contents/lockscreen/LockScreenUi.qml"
MEDIA_CARD="$REPO_ROOT/src/kde/shells/caelestia.desktop/contents/lockscreen/components/MediaCard.qml"

test_shell_exposes_media_status_over_ipc() {
    local content
    content="$(cat "$PLAYERS")"

    assert_contains "$content" 'function status(): string' \
        "Players should expose an IPC snapshot for out-of-process views"
    assert_contains "$content" 'target: "mpris"' \
        "the snapshot must live on the mpris IPC target"
}

test_lockscreen_polls_the_media_snapshot() {
    local content
    content="$(cat "$LOCK_UI")"

    assert_contains "$content" 'send("mpris status")' \
        "the lock screen must poll the shell for the live media state"
    assert_not_contains "$content" 'call mpris getActive' \
        "the lock screen must not fetch media fields one call at a time"
}

test_lockscreen_media_action_uses_local_source() {
    local content
    content="$(cat "$LOCK_UI")"

    assert_contains "$content" 'if (mediaActionSource.actions.includes(action))' \
        "media actions must be verified against mediaActionSource.actions"
    assert_not_contains "$content" 'root.actions.includes' \
        "media actions must not reference non-existent root.actions"
}

test_lockscreen_media_art_avoids_blocked_remote_requests() {
    local players card
    players="$(cat "$PLAYERS")"
    card="$(cat "$MEDIA_CARD")"

    assert_contains "$players" 'artUrl: root.ensureLocalArt(root.getArtUrl(active))' \
        "mpris status must resolve remote artwork to a local cached file"
    assert_contains "$card" '/^https?:\/\//i.test(url)' \
        "MediaCard must never pass http(s) URLs to kscreenlocker_greet Image"
}

run_tests
