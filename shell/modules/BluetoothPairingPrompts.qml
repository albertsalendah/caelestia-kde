import QtQuick
import Quickshell
import Caelestia.Services
import qs.services

// What BlueZ asks while a device pairs (BluetoothAgent, in the plugin), as shell notifications whose
// buttons are the answers. Without an agent BlueZ refuses a device that needs a passkey confirmed
// ("No agent available for request type 2"), and the Nexus page only starts the pairing. Each prompt
// opens expanded, so the answer is one click on the button.
Scope {
    id: root

    // requestId -> { notif, watch }
    property var prompts: ({})

    function title(kind: string, name: string): string {
        switch (kind) {
        case "confirm":
            return qsTr("Pair with %1?").arg(name);
        case "display":
        case "pin":
            return qsTr("Type the code on %1").arg(name);
        case "authorize":
            return qsTr("%1 wants to pair").arg(name);
        default:
            return qsTr("%1 wants to connect").arg(name);
        }
    }

    function body(kind: string, name: string, address: string, code: string): string {
        switch (kind) {
        case "confirm":
            return qsTr("Code: %1\nIf %2 shows a code, it must be the same. A device without a screen shows none: confirm if you started the pairing.").arg(code).arg(name);
        case "display":
        case "pin":
            return qsTr("Type %1 on %2, then press Enter.").arg(code).arg(name);
        case "authorize":
            return qsTr("Allow %1 (%2) to pair with this computer?").arg(name).arg(address);
        default:
            return qsTr("Allow %1 (%2) to connect and use this computer's Bluetooth?").arg(name).arg(address);
        }
    }

    function icon(kind: string): string {
        return kind === "display" || kind === "pin" ? "keyboard" : "bluetooth";
    }

    function actions(kind: string, requestId: int): list<var> {
        if (kind === "display" || kind === "pin")
            return [];

        const yes = kind === "confirm" ? qsTr("Pair") : qsTr("Allow");
        const no = kind === "confirm" ? qsTr("Cancel") : qsTr("Deny");
        return [
            {
                identifier: "reject",
                text: no,
                invoke: () => BluetoothAgent.answer(requestId, false)
            },
            {
                identifier: "accept",
                text: yes,
                invoke: () => BluetoothAgent.answer(requestId, true)
            }
        ];
    }

    function raise(requestId: int, kind: string, name: string, address: string, code: string): void {
        root.drop(requestId);

        const notif = Notifs.addShellNotification({
            summary: root.title(kind, name),
            body: root.body(kind, name, address, code),
            appName: qsTr("Bluetooth"),
            materialIcon: root.icon(kind),
            actions: root.actions(kind, requestId),
            startExpanded: true,
            // BlueZ gives a pairing about a minute: the popup stays as long as the question can be answered.
            expireTimeout: 60000
        });
        // Closing the notification without pressing a button is a "no"; once a request has ended this does nothing.
        const watch = watchComp.createObject(root, {
            target: notif,
            requestId: requestId
        });
        root.prompts[requestId] = {
            notif: notif,
            watch: watch,
            kind: kind,
            name: name,
            address: address
        };
    }

    function drop(requestId: int): void {
        const p = root.prompts[requestId];
        if (!p)
            return;
        delete root.prompts[requestId];
        p.watch.destroy();
        if (!p.notif.closed)
            p.notif.close();
    }

    Connections {
        function onRequestRaised(requestId: int, kind: string, deviceName: string, deviceAddress: string, code: string): void {
            root.raise(requestId, kind, deviceName, deviceAddress, code);
        }

        // The digits typed so far change the same request: its text is rewritten, not stacked.
        function onRequestUpdated(requestId: int, code: string): void {
            const p = root.prompts[requestId];
            if (p) {
                p.notif.body = root.body(p.kind, p.name, p.address, code);
            }
        }

        function onRequestEnded(requestId: int): void {
            root.drop(requestId);
        }

        target: BluetoothAgent
    }

    Component {
        id: watchComp

        Connections {
            required property int requestId

            function onClosedChanged(): void {
                if (target?.closed)
                    BluetoothAgent.answer(requestId, false);
            }
        }
    }
}
