#!/usr/bin/env bash
# Copied files in the clipboard history. upstream's ClipItem (the launcher list and, since v2.8.0, the
# clipboard panel) knew text and images, so a copied file showed as a "file:///..." line. The fork's old
# popout drew one chip per file (a thumbnail or the kind's icon, and the name) in a strip that scrolls
# sideways; ClipItem draws that now, for both lists.

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ITEM="$REPO_ROOT/shell/modules/launcher/items/ClipItem.qml"
HELPER="$REPO_ROOT/shell/utils/scripts/clipfiles.js"

# js EXPR: runs EXPR with the real clipfiles.js loaded.
js() {
    node -e "const src = require('fs').readFileSync('$HELPER', 'utf8').replace(/^\.pragma library/m, '');
        const m = new Function(src + '; return { isFileClip, fileEntries, iconFor, wheelDelta, scrollStrip };')();
        const out = ($1); console.log(typeof out === 'string' ? out : JSON.stringify(out));"
}

test_a_file_clip_is_told_from_text() {
    assert_eq "true" "$(js "m.isFileClip('file:///home/a/x.png file:///home/a/y.txt')")" "file URLs are a file clip"
    assert_eq "false" "$(js "m.isFileClip('file lists are not here')")" "plain text is not"
}

test_every_file_gets_a_name_and_a_kind() {
    assert_eq '[["x.png","image"],["clip.mp4","video"],["notes","file"]]' \
        "$(js "m.fileEntries('file:///h/x.png\nfile:///h/clip.mp4 file:///h/notes').map(e => [e.name, e.kind])")" \
        "the entries carry the name and the kind of file"
}

test_the_strip_gives_the_wheel_back_at_its_ends() {
    assert_eq "-1" "$(js "m.scrollStrip(0, 300, 120)")" "at the start a step towards it goes to the list"
    assert_eq "-1" "$(js "m.scrollStrip(300, 300, -120)")" "at the end too"
    assert_eq "-1" "$(js "m.scrollStrip(0, 0, 120)")" "a strip with nothing to scroll gives it all back"
    assert_eq "180" "$(js "m.scrollStrip(300, 300, 120)")" "in between it moves"
}

test_the_item_draws_the_strip_for_file_clips() {
    local src; src="$(cat "$ITEM")"
    assert_contains "$src" 'import "../../../utils/scripts/clipfiles.js" as ClipFiles' "the item uses the fork's helper"
    assert_contains "$src" 'readonly property bool isFiles: !root.isImage && ClipFiles.isFileClip(' "a file clip is never an image"
    assert_contains "$src" 'visible: !root.isImage && !root.isFiles' "the text line is hidden for files"
    assert_contains "$src" 'component FileThumb: Item' "each chip has a thumbnail"
    assert_contains "$src" 'Math.max(Tokens.sizes.launcher.itemHeight, 44 + Tokens.padding.small * 2)' "a file row is tall enough for its chips"
}

test_a_pinned_clip_is_not_decoded() {
    local src; src="$(cat "$ITEM")"
    assert_contains "$src" 'if (root.isFiles && !root.isPinned)
            decodeProc.exec(["cliphist", "decode", String(root.modelData.id)]);' \
        "a pinned clip has no cliphist entry to read: only the others are decoded in full"
}

test_the_wheel_is_handed_on_when_the_row_cannot_use_it() {
    local src; src="$(cat "$ITEM")"
    assert_contains "$src" 'if (!root.isFiles || next < 0) {
                wheel.accepted = false;' "text and image rows, and a strip at its end, pass the wheel to the list"
}

run_tests
