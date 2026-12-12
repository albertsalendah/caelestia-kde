import QtQuick
import "../../../shell/services/screenorder.js" as ScreenOrder

QtObject {
    Component.onCompleted: {
        const cases = [
            {
                name: "lowest non-zero priority wins",
                outputs: [
                    { name: "DP-2", connected: true, enabled: true, priority: 2 },
                    { name: "DP-3", connected: true, enabled: true, priority: 1 }
                ],
                expected: "DP-3"
            },
            {
                name: "order in the list does not matter",
                outputs: [
                    { name: "DP-3", connected: true, enabled: true, priority: 1 },
                    { name: "DP-2", connected: true, enabled: true, priority: 2 }
                ],
                expected: "DP-3"
            },
            {
                name: "a disabled output cannot be primary",
                outputs: [
                    { name: "DP-3", connected: true, enabled: false, priority: 1 },
                    { name: "DP-2", connected: true, enabled: true, priority: 2 }
                ],
                expected: "DP-2"
            },
            {
                name: "a disconnected output cannot be primary",
                outputs: [
                    { name: "DP-3", connected: false, enabled: true, priority: 1 },
                    { name: "DP-2", connected: true, enabled: true, priority: 2 }
                ],
                expected: "DP-2"
            },
            {
                name: "priority zero means unset",
                outputs: [
                    { name: "DP-2", connected: true, enabled: true, priority: 2 },
                    { name: "DP-3", connected: true, enabled: true, priority: 0 }
                ],
                expected: "DP-2"
            },
            {
                name: "no priorities falls back to no primary",
                outputs: [
                    { name: "DP-2", connected: true, enabled: true },
                    { name: "DP-3", connected: true, enabled: true }
                ],
                expected: ""
            },
            { name: "no outputs", outputs: [], expected: "" },
            { name: "missing outputs", outputs: null, expected: "" }
        ];

        let failures = 0;
        for (const test of cases) {
            const actual = ScreenOrder.primaryName(test.outputs);
            if (actual !== test.expected) {
                console.error(test.name + ": got " + JSON.stringify(actual) + ", expected " + JSON.stringify(test.expected));
                failures++;
            }
        }

        if (failures > 0)
            console.error(failures + " failure(s)");
        else
            console.log("all screen order checks passed");

        Qt.exit(failures > 0 ? 1 : 0);
    }
}
