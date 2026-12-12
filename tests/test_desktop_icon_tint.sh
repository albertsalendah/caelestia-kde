#!/usr/bin/env bash
# suite: fast

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILE_ENTRY="$REPO_ROOT/shell/modules/background/desktopicons/FileEntry.qml"
ENTRY_ICON="$REPO_ROOT/shell/modules/background/desktopicons/EntryIcon.qml"

qml_function() {
    awk -v name="function $2(" '
        index($0, name) { capture = 1 }
        capture { print }
        capture && /^    }$/ { exit }
    ' "$1"
}

test_only_the_bundled_monochrome_set_is_tinted() {
    if ! command -v qml6 >/dev/null 2>&1; then
        skip_test "qml6 not available for runtime execution test"
        return 0
    fi

    local tmp tmp_qml body output
    tmp="$(new_tmpdir)"
    tmp_qml="$tmp/test.qml"
    body="$(qml_function "$FILE_ENTRY" iconIsTintable)"

    if [[ -z "$body" ]]; then
        fail "FileEntry.qml has to define iconIsTintable()"
        return 0
    fi

    {
        printf 'import QtQml\n\nQtObject {\n    id: root\n\n'
        printf '    property string appIcon: ""\n'
        printf '    property bool isImage: false\n'
        printf '    property bool showPreviews: true\n\n'
        printf '%s\n\n' "$body"
        cat <<'EOF'
    Component.onCompleted: {
        appIcon = "/home/user/.local/share/faugus-launcher/icons/battlenet.png";
        print("TEST_ABSOLUTE_ON:" + iconIsTintable(true));
        appIcon = "firefox";
        print("TEST_THEME_ON:" + iconIsTintable(true));
        appIcon = "";
        print("TEST_PLAIN_FILE_ON:" + iconIsTintable(true));
        isImage = true;
        showPreviews = true;
        print("TEST_IMAGE_ON:" + iconIsTintable(true));
        showPreviews = false;
        print("TEST_IMAGE_PREVIEW_OFF:" + iconIsTintable(true));
        showPreviews = true;
        isImage = false;
        appIcon = "firefox";
        print("TEST_THEME_OFF:" + iconIsTintable(false));
        Qt.quit();
    }
}
EOF
    } > "$tmp_qml"

    output="$(QT_FORCE_STDERR_LOGGING=1 QT_LOGGING_TO_CONSOLE=1 QT_QPA_PLATFORM=offscreen qml6 -a core "$tmp_qml" 2>&1 || true)"

    assert_contains "$output" "TEST_ABSOLUTE_ON:false" \
        "an absolute-path icon is a full-colour image and must not be tinted"
    assert_contains "$output" "TEST_THEME_ON:true" \
        "a theme icon comes from the bundled monochrome set and can be tinted"
    assert_contains "$output" "TEST_PLAIN_FILE_ON:true" \
        "a plain file uses a bundled mimetype glyph and can be tinted"
    assert_contains "$output" "TEST_IMAGE_ON:false" \
        "an image thumbnail is full-colour and must not be tinted"
    assert_contains "$output" "TEST_IMAGE_PREVIEW_OFF:true" \
        "an image without previews uses the monochrome glyph and can be tinted"
    assert_contains "$output" "TEST_THEME_OFF:false" \
        "nothing is tinted while Material You icons are off"
}

test_entry_icon_asks_the_entry_whether_to_tint() {
    assert_file_matches "$ENTRY_ICON" 'readonly property bool tinted:.*iconIsTintable\(root\.materialYou\)' \
        "EntryIcon must decide tinting from the entry instead of Material You alone"
}

run_tests
