#!/usr/bin/env bash

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# A Timer or Process that a file starts, stops or restarts by id has to be declared in that file.
# QML reports a missing one only when the line runs ("ReferenceError: saveTimer is not defined"),
# so a merge or an edit that cuts a block too far stays invisible until then.

test_every_timer_and_process_a_file_drives_is_declared_in_it() {
    local out
    out="$(python3 - "$REPO_ROOT/shell" <<'PYEOF'
import os, re, sys
for root, _, files in os.walk(sys.argv[1]):
    for name in files:
        if not name.endswith(".qml"):
            continue
        path = os.path.join(root, name)
        text = open(path, encoding="utf-8").read()
        ids = set(re.findall(r"^\s*id:\s*(\w+)", text, re.M))
        props = set(re.findall(r"(?:property|alias)\s+(?:\w+\s+)*?(\w+)\s*[:\n]", text))
        for m in re.finditer(r"(?<![\w.])(\w*(?:Timer|Proc|Process))\.(?:restart|start|stop|running)\b", text):
            if m.group(1) not in ids and m.group(1) not in props and m.group(1) != "root":
                print(f"{os.path.relpath(path, sys.argv[1])}: {m.group(1)}")
PYEOF
)"
    assert_eq "" "$out" "no file drives a Timer or Process that it does not declare"
}

test_the_desktop_layout_keeps_its_save_timer_and_clipboard_probe() {
    local text
    text="$(cat "$REPO_ROOT/shell/services/DesktopLayout.qml")"
    assert_contains "$text" 'id: saveTimer' "the layout is saved through its timer"
    assert_contains "$text" 'id: clipboardProc' "and the clipboard is probed by its process"
}

run_tests
