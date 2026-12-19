#!/usr/bin/env bash
# What the Bluetooth agent asks is shown by shell/modules/BluetoothPairingPrompts.qml as shell
# notifications whose buttons are the answers. They open expanded (a click on the button is the whole
# answer, not an expansion first) and stay as long as BlueZ waits.

source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODULE="$REPO_ROOT/shell/modules/BluetoothPairingPrompts.qml"

# run_js EXPR: the module's own title/body/icon/actions functions, run in node with stand-ins for the
# agent and for qsTr, then EXPR (printed as JSON).
run_js() {
    python3 - "$MODULE" "$1" <<'PYEOF' | node
import re, sys
src = open(sys.argv[1]).read()
funcs = []
for name in ("title", "body", "icon", "actions"):
    m = re.search(r'^    function %s\(.*?^    }\n' % name, src, re.S | re.M)
    text = m.group(0)
    head, rest = text.split("\n", 1)                              # only the signature carries types
    head = re.sub(r'(\w+): [\w<>]+(?=[,)])', r'\1', head)          # parameter types
    head = re.sub(r'\): [\w<>]+ \{', ') {', head)                   # return type
    text = head + "\n" + rest
    funcs.append(text)
template = """
String.prototype.arg = function (v) { return this.replace(/%\\d/, String(v)); };
const qsTr = s => String(s);
const answers = [];
const BluetoothAgent = { answer: (id, ok) => answers.push([id, ok]) };
const root = {};
@@FUNCS@@
Object.assign(root, { title, body, icon, actions });
const out = (@@EXPR@@);
console.log(JSON.stringify(out));
"""
print(template.replace("@@FUNCS@@", "\n".join(funcs)).replace("@@EXPR@@", sys.argv[2]))
PYEOF
}

test_a_passkey_to_confirm_shows_the_code_and_has_two_buttons() {
    assert_eq '"Pair with AK820?"' "$(run_js 'title("confirm", "AK820")')" "the title names the device"
    assert_contains "$(run_js 'body("confirm", "AK820", "AA:BB", "004242")')" "Code: 004242" "the body carries the six digits"
    assert_eq '["reject","accept"]' "$(run_js 'actions("confirm", 7).map(a => a.identifier)')" "a no and a yes, yes last"
}

test_the_buttons_answer_the_request_they_belong_to() {
    assert_eq '[[7,false],[7,true]]' "$(run_js '(actions("confirm", 7).forEach(a => a.invoke()), answers)')" \
        "reject answers no and accept answers yes, for request 7"
    assert_eq '[[3,false],[3,true]]' "$(run_js '(actions("service", 3).forEach(a => a.invoke()), answers)')" "the same for a service request"
}

test_a_code_to_type_has_no_buttons() {
    assert_eq '[]' "$(run_js 'actions("display", 1)')" "a code shown for the keyboard needs no answer"
    assert_eq '[]' "$(run_js 'actions("pin", 1)')" "nor a PIN"
    assert_contains "$(run_js 'body("display", "AK820", "AA:BB", "123456")')" "Type 123456 on AK820" "it says what to type and where"
}

test_incoming_requests_say_who_asks() {
    assert_contains "$(run_js 'body("authorize", "Pixel", "AA:BB:CC", "")')" "Pixel (AA:BB:CC)" "a pairing request names the device and its address"
    assert_contains "$(run_js 'title("service", "Pixel")')" "Pixel wants to connect" "so does a service request"
}

test_every_prompt_opens_expanded_and_waits_long_enough() {
    local src; src="$(cat "$MODULE")"
    assert_contains "$src" 'startExpanded: true' "the buttons are showing when the notification appears"
    assert_contains "$src" 'expireTimeout: 60000' "the popup stays for as long as BlueZ waits for the answer"
    assert_contains "$src" 'if (target?.closed)
                    BluetoothAgent.answer(requestId, false);' "closing a prompt without a button is a no"
    assert_contains "$src" 'target: BluetoothAgent' "the module listens to the agent"
}

test_the_notification_layer_honours_start_expanded() {
    assert_file_contains "$REPO_ROOT/shell/services/NotifData.qml" 'property bool startExpanded' "the notification carries the flag"
    assert_file_contains "$REPO_ROOT/shell/services/Notifs.qml" 'startExpanded: params.startExpanded ?? false' "addShellNotification passes it on"
    assert_file_contains "$REPO_ROOT/shell/services/Notifs.qml" 'expireTimeout: params.expireTimeout ?? GlobalConfig.notifs.defaultExpireTimeout' "and the timeout, with the default"
    assert_file_contains "$REPO_ROOT/shell/modules/notifications/Notification.qml" \
        'property bool expanded: Config.notifs.openExpanded || (modelData?.startExpanded ?? false)' "the popup opens expanded for such a notification"
}

test_the_module_is_started_with_the_shell() {
    assert_file_contains "$REPO_ROOT/shell/shell.qml" 'BluetoothPairingPrompts {}' "it is part of the shell next to the reconnect helper"
}

run_tests
