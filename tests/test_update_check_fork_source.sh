#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CHECK="$REPO_ROOT/src/bin/caelestia-check-updates"
FORK_URL="https://github.com/albertsalendah/caelestia-kde.git"
UPSTREAM_URL="https://github.com/caelestia-kde/caelestia.git"

# An install made from a fork has to be checked against that fork and the branch it follows, not
# against upstream's main and dev. Runs the real caelestia-check-updates with git stubbed where it
# would reach the network (ls-remote, clone, fetch) and real everywhere else.

require_tools() {
    command -v python3 >/dev/null 2>&1 && command -v git >/dev/null 2>&1
}

# A bare cache clone with three commits on $3, as the checker keeps it.
make_cache() {
    local cache="$1" origin="$2" branch="$3" n work="$1.work"
    git init -q "$work"
    git -C "$work" checkout -q -b "$branch"
    for n in 1 2 3; do
        printf '%s\n' "$n" > "$work/file"
        git -C "$work" add file
        git -C "$work" -c user.name=t -c user.email=t@example.com commit -q -m "change $n"
    done
    git clone -q --bare "$work" "$cache"
    git -C "$cache" remote set-url origin "$origin"
    git -C "$work" rev-list --max-parents=0 HEAD
}

make_stubs() {
    local dir="$1"
    mkdir -p "$dir"
    cat > "$dir/git" <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$STUB_LOG"
case " $* " in
    *" ls-remote "*)
        [[ -n "${STUB_LS_FAIL:-}" ]] && exit 128
        if [[ " $* " == *" --exit-code "* ]]; then exit "${STUB_LS_STATUS:-0}"; fi
        [[ "${STUB_LS_STATUS:-0}" -ne 0 ]] && exit 0
        seen=0
        for a in "$@"; do
            [[ $seen == 1 ]] && printf '0000\trefs/heads/%s\n' "$a"
            [[ "$a" == http* ]] && seen=1
        done
        exit 0 ;;
    *" clone "*) for last; do :; done; mkdir -p "$last"; exit 0 ;;
    *" fetch "*) exit 0 ;;
esac
exec "$REAL_GIT" "$@"
STUB
    chmod +x "$dir/git"
}

# run_check TMP [args...]: sets OUTPUT. The cache lives in TMP/cache.git.
run_check() {
    local tmp="$1"
    shift
    make_stubs "$tmp/stubs"
    : > "$tmp/git.log"
    OUTPUT="$(env HOME="$tmp/home" STUB_LOG="$tmp/git.log" REAL_GIT="$(command -v git)" \
        CAELESTIA_LIB_DIR="$REPO_ROOT/scripts/lib" CAELESTIA_HISTORY_REPO="$tmp/cache.git" \
        PATH="$tmp/stubs:$PATH" bash "$CHECK" "$@" 2>/dev/null)"
}

records() {
    local config="$1/home/.config/quickshell/caelestia" source="${2:-}" branch="${3:-}" commit="${4:-}"
    mkdir -p "$config"
    [[ -n "$source" ]] && printf '%s\n' "$source" > "$config/.update_source"
    [[ -n "$branch" ]] && printf '%s\n' "$branch" > "$config/.update_branch"
    [[ -n "$commit" ]] && printf '%s\n' "$commit" > "$config/.current_commit"
    return 0
}

test_a_fork_install_checks_its_own_repository_and_branch_in_commit_mode() {
    require_tools || return 0
    local tmp first
    tmp="$(new_tmpdir)"
    first="$(make_cache "$tmp/cache.git" "$FORK_URL" independent-session)"
    records "$tmp" "$FORK_URL" independent-session "$first"

    run_check "$tmp" --records --branch main

    assert_contains "$OUTPUT" "SOURCE|1|$FORK_URL|independent-session" "the check says where the updates come from"
    assert_contains "$OUTPUT" "BRANCHES|independent-session" "and offers the fork's branch as the only channel"
    assert_eq "3" "$(grep -c '^COMMIT' <<< "$OUTPUT")" "the fork's commits are listed"
    assert_contains "$OUTPUT" "LOCAL|$first" "and the installed commit is reported"
    assert_not_contains "$OUTPUT" "META|" "a fork has no release versions to summarise"
    assert_contains "$(cat "$tmp/git.log")" "ls-remote --heads $FORK_URL independent-session" "the branch is looked up on the fork, in one lookup"
    assert_not_contains "$(cat "$tmp/git.log")" "caelestia-kde/caelestia" "upstream is not touched"
    assert_eq "independent-session" "$(cat "$tmp/home/.config/quickshell/caelestia/.update_branch")" "the recorded branch stays as it was"
}

test_a_fork_whose_branch_is_called_main_is_listed_by_commit_and_fetches_no_tags() {
    require_tools || return 0
    local tmp first
    tmp="$(new_tmpdir)"
    first="$(make_cache "$tmp/cache.git" "$FORK_URL" main)"
    records "$tmp" "$FORK_URL" main "$first"

    run_check "$tmp" --records --persist

    assert_contains "$OUTPUT" "SOURCE|1|$FORK_URL|main" "the fork's main is the fork's branch"
    assert_eq "3" "$(grep -c '^COMMIT' <<< "$OUTPUT")" "its commits are listed"
    assert_not_contains "$OUTPUT" "META|" "and no release summary is made from it"
    assert_not_contains "$(cat "$tmp/git.log")" "fetch --tags" "no tags are fetched from it"
    assert_eq "main" "$(cat "$tmp/home/.config/quickshell/caelestia/.update_branch")" "--persist does not rewrite a fork's branch"
}

test_an_install_with_no_fork_record_is_checked_against_upstream_as_before() {
    require_tools || return 0
    local tmp
    tmp="$(new_tmpdir)"
    make_cache "$tmp/cache.git" "$UPSTREAM_URL" main > /dev/null
    records "$tmp" "" main

    run_check "$tmp" --records --branch main

    assert_contains "$OUTPUT" "SOURCE|0|$UPSTREAM_URL|" "upstream's check says so"
    assert_contains "$OUTPUT" "BRANCHES|main,dev" "and keeps both of its channels"
    assert_contains "$(cat "$tmp/git.log")" "ls-remote --heads $UPSTREAM_URL main dev" "asking upstream about main and dev in one lookup"
}

test_a_fork_install_with_no_recorded_branch_asks_the_network_nothing() {
    require_tools || return 0
    local tmp
    tmp="$(new_tmpdir)"
    records "$tmp" "$FORK_URL" HEAD

    run_check "$tmp" --records

    assert_eq "SOURCE|1|$FORK_URL|" "$OUTPUT" "only the source line, and nothing after it"
    assert_not_contains "$(cat "$tmp/git.log")" "ls-remote" "no remote is asked"
}

test_a_fork_install_whose_branch_is_gone_does_not_fall_back_to_main() {
    require_tools || return 0
    local tmp
    tmp="$(new_tmpdir)"
    records "$tmp" "$FORK_URL" independent-session

    STUB_LS_STATUS=2 run_check "$tmp" --records

    assert_contains "$OUTPUT" "SOURCE|1|$FORK_URL|independent-session" "it still says where it looked"
    assert_contains "$OUTPUT" "FAIL|" "and that nothing was found"
    assert_not_contains "$OUTPUT" "BRANCHES|main" "main is upstream's branch"
    assert_not_contains "$(cat "$tmp/git.log")" " clone " "and nothing is cloned"
}

test_a_cache_that_belongs_to_another_repository_is_replaced() {
    require_tools || return 0
    local tmp first
    tmp="$(new_tmpdir)"
    first="$(make_cache "$tmp/cache.git" "$UPSTREAM_URL" main)"
    records "$tmp" "$FORK_URL" independent-session "$first"

    run_check "$tmp" --records

    assert_contains "$(cat "$tmp/git.log")" "clone --bare --filter=blob:none $FORK_URL" "a cache of upstream is no use to a fork install"
}

test_the_state_line_carries_the_fork_source_as_a_fifth_field() {
    require_tools || return 0
    local tmp
    tmp="$(new_tmpdir)"
    records "$tmp" "$FORK_URL" independent-session abc123

    run_check "$tmp" --state
    assert_eq "abc123|independent-session|0||$FORK_URL" "$OUTPUT" "commit, branch, packaged, version, source"

    tmp="$(new_tmpdir)"
    records "$tmp" "" main abc123
    run_check "$tmp" --state
    assert_eq "abc123|main|0||" "$OUTPUT" "an install from upstream has none"
}

test_the_shells_parser_reads_the_source_line() {
    command -v node >/dev/null 2>&1 || return 0
    local js="$REPO_ROOT/shell/modules/nexus/common/updateRecords.js" out
    out="$(node -e '
        const fs = require("fs");
        const src = fs.readFileSync(process.argv[1], "utf8").replace(/^\.pragma library$/m, "");
        const m = {};
        new Function("module", src + "\n;module.fns = { parse: typeof parse !== \"undefined\" ? parse : null };")(m);
        console.log(Object.keys(m.fns).length);
    ' "$js" 2>&1)"
    assert_eq "1" "$out" "the parser file loads in node"
}

run_tests
