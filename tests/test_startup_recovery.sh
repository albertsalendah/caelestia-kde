#!/usr/bin/env bash
# suite: fast
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

test_reports_missing_library_without_misidentifying_a_working_module() {
    command -v cc >/dev/null || { skip_test 'C compiler not installed'; return; }
    command -v ldd >/dev/null || { skip_test 'ldd not installed'; return; }
    local temp output rc
    temp="$(mktemp -d)"
    mkdir -p "$temp/import path/Caelestia/Test" "$temp/other plugins"
    printf 'int dependency(void) { return 1; }\n' > "$temp/dependency.c"
    printf 'extern int dependency(void); int module(void) { return dependency(); }\n' > "$temp/module.c"
    cc -shared -fPIC "$temp/dependency.c" -Wl,-soname,librecoveryfixture.so -o "$temp/librecoveryfixture.so"
    cc -shared -fPIC "$temp/module.c" -L"$temp" -lrecoveryfixture -Wl,-rpath,"$temp" -o "$temp/import path/Caelestia/Test/libcaelestia-fixture.so"
    output="$(QML2_IMPORT_PATH="$temp/import path" bash "$ROOT/shell/scripts/check-qml-libraries.sh" 2>&1)"; rc=$?
    assert_eq "$rc" 0 'working dependencies should pass'
    rm "$temp/librecoveryfixture.so"
    output="$(QML2_IMPORT_PATH="$temp/import path" bash "$ROOT/shell/scripts/check-qml-libraries.sh" 2>&1)"; rc=$?
    assert_eq "$rc" 1 'a missing dependency should be detected'
    assert_contains "$output" 'librecoveryfixture.so => not found' 'the missing library should be named'
    assert_contains "$output" 'libcaelestia-fixture.so' 'the broken module should be named'

    mkdir -p "$temp/bin" "$temp/runtime"
    cat > "$temp/bin/notify-send" <<'MOCK'
#!/bin/bash
printf 'notification\n' >> "$RECOVERY_NOTIFICATION_LOG"
MOCK
    chmod +x "$temp/bin/notify-send"
    export RECOVERY_NOTIFICATION_LOG="$temp/notifications"
    for _ in 1 2; do
        XDG_RUNTIME_DIR="$temp/runtime" PATH="$temp/bin:$PATH" QML2_IMPORT_PATH="$temp/import path" bash "$ROOT/shell/scripts/check-qml-libraries.sh" >/dev/null 2>&1 || true
    done
    assert_eq 1 "$(wc -l < "$temp/notifications")" 'restarts should not flood notifications'
    cc -shared -fPIC "$temp/dependency.c" -Wl,-soname,librecoveryfixture.so -o "$temp/librecoveryfixture.so"
    XDG_RUNTIME_DIR="$temp/runtime" PATH="$temp/bin:$PATH" QML2_IMPORT_PATH="$temp/import path" bash "$ROOT/shell/scripts/check-qml-libraries.sh" >/dev/null 2>&1
    assert_file_missing "$temp/runtime/caelestia-missing-libraries-notified"
    rm "$temp/librecoveryfixture.so"
    XDG_RUNTIME_DIR="$temp/runtime" PATH="$temp/bin:$PATH" QML2_IMPORT_PATH="$temp/import path" bash "$ROOT/shell/scripts/check-qml-libraries.sh" >/dev/null 2>&1 || true
    assert_eq 2 "$(wc -l < "$temp/notifications")" 'a new failure after repair should notify again'
    unset RECOVERY_NOTIFICATION_LOG
    rm -rf "$temp"
}

run_tests
