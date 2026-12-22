#!/usr/bin/env bash
# A headless update (the shell starts it with no terminal) kept asking for the password: with no
# terminal sudo keeps its ticket per parent process, so every script the updater starts asked
# again (4 or 5 dialogs). The answer to the first dialog is now kept in a private kernel keyring
# for the run. These tests run the real functions against the real keyring (inside a session of
# their own) with a stand-in for the graphical helper, and read the wiring of the updater as text.
# They skip where keyctl does not work.

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPDATE="$REPO_ROOT/src/bin/caelestia-update"
ANSWER="Pa55 w0rd's \"quoted\" \$HOME"

have_keyring() {
    command -v keyctl >/dev/null 2>&1 && keyctl session - true >/dev/null 2>&1
}

# keyring_case TMP BODY: runs BODY in a bash of a keyring session of its own, with the updater's
# functions loaded and a stand-in for the real helper that logs each ask in $TMP/asks and answers
# with $STUB_ANSWER (or with what $TMP/answers holds, one line per ask, when that file exists).
keyring_case() {
    local tmp="$1" body="$2"
    : > "$tmp/asks"
    cat > "$tmp/real" << 'REAL_EOF'
#!/usr/bin/env bash
echo ask >> "$TMP/asks"
[ -f "$TMP/cancel" ] && exit 1
if [ -f "$TMP/answers" ]; then
    sed -n "$(wc -l < "$TMP/asks")p" "$TMP/answers"
else
    printf '%s\n' "$STUB_ANSWER"
fi
REAL_EOF
    chmod +x "$tmp/real"
    TMP="$tmp" UPDATE="$UPDATE" STUB_ANSWER="$ANSWER" CAELESTIA_KEYRING=1 \
        keyctl session - bash -c 'source "$UPDATE"; use_cached_askpass "$TMP/real" "$TMP/askpass-once" || exit 10; '"$body" 2>&1
}

test_the_first_answer_is_asked_for_once_sudo_has_accepted_it() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    out="$(keyring_case "$tmp" '
        a1="$("$CAELESTIA_ASKPASS" "[sudo] password:")"
        a2="$("$CAELESTIA_ASKPASS" "[sudo] password:")"
        mark_sudo_answer_good
        a3="$("$CAELESTIA_ASKPASS" "[sudo] password:")"
        a4="$("$CAELESTIA_ASKPASS" "[sudo] password:")"
        [ "$a1" = "$STUB_ANSWER" ] && [ "$a2" = "$a1" ] && [ "$a3" = "$a1" ] && [ "$a4" = "$a1" ] && echo "same answer every time"
        echo "asks: $(wc -l < "$TMP/asks")"')"
    assert_contains "$out" "same answer every time" "a password with quotes and a dollar sign comes back unchanged"
    assert_contains "$out" "asks: 2" "asked until sudo accepted it, then never again"
    rm -rf "$tmp"
}

test_an_answer_sudo_rejected_is_dropped_and_asked_for_again() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    printf '%s\n' "wrong" "right" > "$tmp/answers"
    out="$(keyring_case "$tmp" '
        a1="$("$CAELESTIA_ASKPASS" "p")"
        a2="$("$CAELESTIA_ASKPASS" "p")"
        mark_sudo_answer_good
        a3="$("$CAELESTIA_ASKPASS" "p")"
        echo "got: $a1 $a2 $a3"
        echo "asks: $(wc -l < "$TMP/asks")"')"
    assert_contains "$out" "got: wrong right right" "the rejected answer is not given twice; the new one is kept"
    assert_contains "$out" "asks: 2" "and only the rejected one cost a second dialog"
    rm -rf "$tmp"
}

test_a_cancelled_dialog_stores_nothing_and_fails() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    : > "$tmp/cancel"
    out="$(keyring_case "$tmp" '
        "$CAELESTIA_ASKPASS" "p" >/dev/null; echo "status: $?"
        keyctl search @s user caelestia-update-sudo >/dev/null 2>&1 && echo "stored" || echo "nothing stored"')"
    assert_contains "$out" "status: 1" "sudo is told the dialog was cancelled"
    assert_contains "$out" "nothing stored" "and no answer is kept"
    rm -rf "$tmp"
}

test_releasing_forgets_the_answer() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    out="$(keyring_case "$tmp" '
        "$CAELESTIA_ASKPASS" "p" >/dev/null
        mark_sudo_answer_good
        release_sudo_answer
        keyctl search @s user caelestia-update-sudo >/dev/null 2>&1 && echo "answer still there" || echo "answer gone"
        keyctl search @s user caelestia-update-sudo-ok >/dev/null 2>&1 && echo "mark still there" || echo "mark gone"
        "$CAELESTIA_ASKPASS" "p" >/dev/null
        echo "asks: $(wc -l < "$TMP/asks")"')"
    assert_contains "$out" "answer gone" "the answer is revoked"
    assert_contains "$out" "mark gone" "and so is the mark that it was accepted"
    assert_contains "$out" "asks: 2" "a later ask has to go to the dialog again"
    rm -rf "$tmp"
}

test_the_answer_is_in_the_keyring_and_nowhere_else() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out leaks
    tmp="$(new_tmpdir)"
    out="$(keyring_case "$tmp" '
        "$CAELESTIA_ASKPASS" "p" >/dev/null
        mark_sudo_answer_good
        grep -r -l -F -- "$STUB_ANSWER" "$TMP" 2>/dev/null | sed "s#^#leak: #"
        echo done')"
    leaks="$(grep -c '^leak:' <<< "$out" || true)"
    assert_contains "$out" "done" "the case ran"
    assert_eq "0" "$leaks" "no file of the run, the wrapper included, holds the answer"
    rm -rf "$tmp"
}

test_the_key_is_possessor_only_and_expires() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    [[ -r /proc/keys ]] || { skip_test "/proc/keys is not readable"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    out="$(keyring_case "$tmp" '
        "$CAELESTIA_ASKPASS" "p" >/dev/null
        mark_sudo_answer_good
        awk "/ caelestia-update-sudo(-ok)?: /{print \"key\", \$4, \$5}" /proc/keys')"
    assert_eq "2" "$(grep -c '^key ' <<< "$out" || true)" "the answer and the mark are both there"
    assert_eq "0" "$(grep '^key ' <<< "$out" | grep -v ' 3f000000$' | grep -c . || true)" "only a holder of the keyring may read, search or change them"
    assert_eq "0" "$(grep '^key perm ' <<< "$out" | grep -c . || true)" "none of them is permanent: the kernel expires them"
    rm -rf "$tmp"
}

test_a_process_in_another_session_cannot_find_the_answer() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    out="$(keyring_case "$tmp" '
        "$CAELESTIA_ASKPASS" "p" >/dev/null
        keyctl session - bash -c "keyctl search @s user caelestia-update-sudo >/dev/null 2>&1" \
            && echo "other session found it" || echo "other session cannot see it"')"
    assert_contains "$out" "other session cannot see it" "the keyring belongs to this run"
    rm -rf "$tmp"
}

test_without_a_private_keyring_the_real_helper_is_used() {
    local out
    out="$(env -u CAELESTIA_KEYRING bash -c 'source "$1"; use_cached_askpass /bin/true "$2/w"; echo "status=$? asks=[${CAELESTIA_ASKPASS:-}]"; [ -e "$2/w" ] && echo "wrapper written" || echo "no wrapper"' _ "$UPDATE" "$(new_tmpdir)" 2>&1)"
    assert_contains "$out" "status=1 asks=[]" "nothing is set outside a private keyring"
    assert_contains "$out" "no wrapper" "and no wrapper is written"
}

test_the_updater_enters_a_private_keyring_once() {
    have_keyring || { skip_test "keyctl does not work here"; return 0; }
    local tmp out
    tmp="$(new_tmpdir)"
    cat > "$tmp/probe.sh" << 'PROBE_EOF'
#!/usr/bin/env bash
source "$UPDATE"
enter_private_keyring "$@"
echo "keyring=${CAELESTIA_KEYRING:-0} args=$*"
PROBE_EOF
    chmod +x "$tmp/probe.sh"
    # The container runs as root, which the function leaves alone by design: say who we are.
    mkdir -p "$tmp/stubs"
    printf '#!/bin/sh\necho 1000\n' > "$tmp/stubs/id"
    chmod +x "$tmp/stubs/id"
    out="$(env -u CAELESTIA_KEYRING PATH="$tmp/stubs:$PATH" UPDATE="$UPDATE" "$tmp/probe.sh" a "b c" 2>&1)"
    assert_contains "$out" "keyring=1 args=a b c" "run again in a keyring of its own, with its arguments"
    assert_eq "1" "$(grep -c 'keyring=' <<< "$out" || true)" "and the first run does not go on"
    out="$(PATH="$tmp/stubs:$PATH" UPDATE="$UPDATE" CAELESTIA_KEYRING=1 "$tmp/probe.sh" a 2>&1)"
    assert_contains "$out" "keyring=1 args=a" "inside one already it only goes on (no loop)"
    out="$(env -u CAELESTIA_KEYRING UPDATE="$UPDATE" "$tmp/probe.sh" a 2>&1)"
    [[ "$(id -u)" -ne 0 ]] || assert_contains "$out" "keyring=0 args=a" "as root it leaves things as they are"
    rm -rf "$tmp"
}

test_every_ask_in_a_headless_run_goes_through_the_wrapper() {
    local text
    text="$(cat "$UPDATE")"
    assert_contains "$text" 'SUDO_ASKPASS="${CAELESTIA_ASKPASS:-$helper}"' "the sudo shim asks through the wrapper"
    assert_contains "$text" 'askpass_bin="${CAELESTIA_ASKPASS:-$askpass_bin}"' "and so do the first ask and the scripts that inherit it"
    assert_contains "$text" "use_cached_askpass \"\$askpass_bin\" || true" "the wrapper is set up before the first ask"
    assert_contains "$text" "trap 'release_sudo_answer; " "the answer is revoked when the updater ends"
    assert_contains "$text" 'release_sudo_answer; die "Failed to obtain administrator privileges."' "and when the first ask fails"
    assert_contains "$text" 'release_sudo_answer; die "Failed to obtain administrator privileges."; }
        mark_sudo_answer_good' "and when it works the answer is marked as accepted, which is what lets later asks reuse it"
    assert_contains "$text" 'if [ "$INTERACTIVE" -eq 0 ] && find_trusted_askpass >/dev/null 2>&1; then
    enter_private_keyring "$@"' "only when nobody watches and the graphical dialog is the way to ask"
    local enter args
    enter="$(grep -n 'enter_private_keyring "\$@"' "$UPDATE" | head -1 | cut -d: -f1)"
    args="$(grep -n '^STAGE_REQUEST=0' "$UPDATE" | head -1 | cut -d: -f1)"
    assert_eq "1" "$([[ "$enter" -lt "$args" ]] && echo 1 || echo 0)" "before the arguments are read, so they are passed on whole"
}

run_tests
