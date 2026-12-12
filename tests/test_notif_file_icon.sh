#!/usr/bin/env bash
# suite: fast

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ICONS_QML="$REPO_ROOT/shell/utils/Icons.qml"
NOTIF_POPUP="$REPO_ROOT/shell/modules/notifications/Notification.qml"
NOTIF_GROUP="$REPO_ROOT/shell/modules/sidebar/NotifGroup.qml"

test_icons_defines_get_notif_app_icon() {
    local content
    content="$(cat "$ICONS_QML")"

    assert_contains "$content" 'function getNotifAppIcon(icon: string): string' \
        "Icons.qml must define getNotifAppIcon typed function"
    assert_contains "$content" 'if (!icon.startsWith("file://") && !icon.startsWith("/"))' \
        "a theme icon name is the only thing that reaches Quickshell.iconPath unchecked"
    assert_contains "$content" 'notificationIconExtensions.includes(extension)' \
        "a path the sender chose is only opened when it names a picture"
    assert_contains "$content" 'Quickshell.iconPath(icon, true)' \
        "getNotifAppIcon must check theme icon existence via two-arg Quickshell.iconPath"
    assert_contains "$content" 'function notifDesktopIcon(name: string): string' \
        "Icons.qml must define notifDesktopIcon fallback for missing theme icons"
    assert_contains "$content" 'function resolveNotifIconPath(icon: string, fallback: string): string' \
        "Icons.qml must define resolveNotifIconPath helper"
}

# The function is read out of the singleton rather than copied into the fixture, so this test
# cannot drift from what ships.
qml_function() {
    awk -v name="function $2(" '
        index($0, name) { capture = 1 }
        capture { print }
        capture && /^    }$/ { exit }
    ' "$1"
}

test_get_notif_app_icon_runtime_resolution() {
    if ! command -v qml6 >/dev/null 2>&1; then
        skip_test "qml6 not available for runtime execution test"
        return 0
    fi

    local tmp tmp_qml output body resolve_body desktop_body extensions
    tmp="$(new_tmpdir)"
    tmp_qml="$tmp/test.qml"
    resolve_body="$(qml_function "$ICONS_QML" resolveNotifIconPath)"
    body="$(qml_function "$ICONS_QML" getNotifAppIcon)"
    desktop_body="$(qml_function "$ICONS_QML" notifDesktopIcon)"
    extensions="$(grep -F 'readonly property list<string> notificationIconExtensions:' "$ICONS_QML" | sed 's/^ *//')"

    if [[ -z "$resolve_body" || -z "$body" || -z "$desktop_body" || -z "$extensions" ]]; then
        fail "getNotifAppIcon, resolveNotifIconPath, notifDesktopIcon, and its extension list have to be readable out of Icons.qml"
        return 0
    fi

    # QML property names cannot start with a capital, so the Quickshell singletons the
    # functions call come from a stub module.
    mkdir -p "$tmp/Quickshell"
    printf 'module Quickshell\nsingleton Quickshell 1.0 Quickshell.qml\nsingleton DesktopEntries 1.0 DesktopEntries.qml\n' > "$tmp/Quickshell/qmldir"
    cat > "$tmp/Quickshell/Quickshell.qml" <<'EOF'
pragma Singleton
import QtQml

QtObject {
    function iconPath(icon, check) {
        if (check === true && (icon === "wechat" || icon === "no-such-app" || icon === "signal" || icon === "file-uri-app" || icon === "bad-ext" || icon === "nonexistent-theme-icon"))
            return "";
        return "THEME_ICON:" + icon;
    }
}
EOF
    cat > "$tmp/Quickshell/DesktopEntries.qml" <<'EOF'
pragma Singleton
import QtQml

QtObject {
    property var applications: QtObject {
        property var values: [
            ({ id: "com.tencent.WeChat.desktop", startupClass: "WeChat", icon: "/opt/wechat/wechat.png" }),
            ({ id: "org.signal.Signal.desktop", startupClass: "Signal", icon: "signal-desktop" }),
            ({ id: "file-uri-app.desktop", startupClass: "", icon: "file:///opt/app/icon.svg" }),
            ({ id: "bad-ext.desktop", startupClass: "", icon: "/etc/shadow" })
        ]
    }

    function heuristicLookup(name) {
        return null;
    }
}
EOF

    {
        printf 'import QtQml\nimport Quickshell\n\nQtObject {\n    id: root\n\n'
        printf '    %s\n\n' "$extensions"
        printf '%s\n\n' "$resolve_body"
        printf '%s\n\n' "$body"
        printf '%s\n\n' "$desktop_body"
        cat <<'EOF'
    Component.onCompleted: {
        print("TEST_FILE_URI:" + getNotifAppIcon("file:///home/user/app.png"));
        print("TEST_ABSOLUTE_PATH:" + getNotifAppIcon("/opt/google/chrome/icon.png"));
        print("TEST_THEME_NAME:" + getNotifAppIcon("firefox"));
        print("TEST_DESKTOP_FALLBACK:" + getNotifAppIcon("wechat"));
        print("TEST_HYPHEN_DESKTOP_ID:" + getNotifAppIcon("file-uri-app"));
        print("TEST_STARTUP_CLASS:" + getNotifAppIcon("signal"));
        print("TEST_BAD_EXT_DESKTOP:[" + getNotifAppIcon("bad-ext") + "]");
        print("TEST_MISSING:[" + getNotifAppIcon("no-such-app") + "]");
        print("TEST_EMPTY:[" + getNotifAppIcon("") + "]");
        print("TEST_NOT_A_PICTURE:" + getNotifAppIcon("/home/user/.ssh/id_rsa"));
        print("TEST_FILE_URI_NOT_A_PICTURE:" + getNotifAppIcon("file:///etc/shadow"));
        print("TEST_QUERY_BYPASS:" + getNotifAppIcon("file:///etc/passwd?.png"));
        Qt.quit();
    }
}
EOF
    } > "$tmp_qml"

    output="$(QT_FORCE_STDERR_LOGGING=1 QT_LOGGING_TO_CONSOLE=1 QT_QPA_PLATFORM=offscreen qml6 -a core -I "$tmp" "$tmp_qml" 2>&1 || true)"

    assert_contains "$output" "TEST_FILE_URI:file:///home/user/app.png" \
        "getNotifAppIcon must preserve file:// URIs without double-prefixing"
    assert_contains "$output" "TEST_ABSOLUTE_PATH:file:///opt/google/chrome/icon.png" \
        "getNotifAppIcon must prefix absolute paths with file://"
    assert_contains "$output" "TEST_THEME_NAME:THEME_ICON:firefox" \
        "getNotifAppIcon must delegate standard icon names to Quickshell.iconPath"
    assert_contains "$output" "TEST_DESKTOP_FALLBACK:file:///opt/wechat/wechat.png" \
        "getNotifAppIcon must fall back to notifDesktopIcon when the theme misses"
    assert_contains "$output" "TEST_HYPHEN_DESKTOP_ID:file:///opt/app/icon.svg" \
        "notifDesktopIcon must match hyphenated desktop entry ids"
    assert_contains "$output" "TEST_STARTUP_CLASS:THEME_ICON:signal-desktop" \
        "notifDesktopIcon must match desktop entry startupClass"
    assert_contains "$output" "TEST_BAD_EXT_DESKTOP:[]" \
        "notifDesktopIcon must reject non-picture desktop entry icon paths"
    assert_contains "$output" "TEST_MISSING:[]" \
        "getNotifAppIcon must return empty string when neither theme nor desktop entry resolves"
    assert_contains "$output" "TEST_EMPTY:[]" \
        "getNotifAppIcon must return empty string for empty input"
    assert_contains "$output" "TEST_NOT_A_PICTURE:THEME_ICON:application-x-executable" \
        "a path that is not a picture must not be opened on the sender's say-so"
    assert_contains "$output" "TEST_FILE_URI_NOT_A_PICTURE:THEME_ICON:application-x-executable" \
        "nor a file:// URI that is not a picture"
    assert_contains "$output" "TEST_QUERY_BYPASS:THEME_ICON:application-x-executable" \
        "nor a file:// URI with a query string spoofing a picture extension"
}

test_notification_popup_binds_get_notif_app_icon() {
    local popup
    popup="$(cat "$NOTIF_POPUP")"

    assert_contains "$popup" 'readonly property string appIconSource: Icons.getNotifAppIcon(root.modelData?.appIcon ?? "")' \
        "Notification popup must resolve appIconSource via Icons.getNotifAppIcon"
    assert_contains "$popup" 'source: root.appIconSource' \
        "Notification popup ColouredIcon must bind root.appIconSource"
    assert_not_contains "$popup" 'source: Quickshell.iconPath(root.modelData' \
        "Notification popup ColouredIcon must not directly call Quickshell.iconPath"
    assert_file_matches "$NOTIF_POPUP" 'layer\.enabled: root\.modelData(\?\.appIcon\?\.endsWith\("symbolic"\) \?\? false|\.appIcon\.endsWith\("symbolic"\))' \
        "Notification popup must preserve symbolic icon colorization guard"
}

test_sidebar_notif_group_binds_get_notif_app_icon() {
    local sidebar
    sidebar="$(cat "$NOTIF_GROUP")"

    assert_contains "$sidebar" 'readonly property string appIconSource: Icons.getNotifAppIcon(root.appIcon)' \
        "NotifGroup must resolve appIconSource via Icons.getNotifAppIcon"
    local matches
    matches="$(grep -c 'source: root.appIconSource' <<<"$sidebar" || true)"
    assert_eq "2" "$matches" "NotifGroup must bind root.appIconSource for both group header and badge"

    assert_not_contains "$sidebar" 'source: Quickshell.iconPath(root.appIcon)' \
        "NotifGroup must not directly call Quickshell.iconPath"
    assert_contains "$sidebar" 'layer.enabled: root.appIcon.endsWith("symbolic")' \
        "NotifGroup must preserve symbolic icon colorization guard"
}

run_tests
