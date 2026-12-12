import QtQuick
import "../../../src/sddm/themes/mini/components/KeyInput.js" as KeyInput

QtObject {
    Component.onCompleted: {
        const texts = ["a", "7", " ", "\r", "\t", "\u001b", "", "ab", "\u007f"];
        const expected = [true, true, true, false, false, false, false, false, false];
        let failures = 0;

        for (let i = 0; i < texts.length; i++) {
            const actual = KeyInput.isPrintable(texts[i]);
            if (actual !== expected[i]) {
                console.error("isPrintable(" + JSON.stringify(texts[i]) + ") = " + actual + ", expected " + expected[i]);
                failures++;
            }
        }

        if (KeyInput.firstInputText("p") !== "p") {
            console.error("firstInputText should keep a printable key");
            failures++;
        }
        if (KeyInput.firstInputText("\r") !== "") {
            console.error("firstInputText should drop Enter");
            failures++;
        }
        if (KeyInput.firstInputText("\t") !== "") {
            console.error("firstInputText should drop Tab");
            failures++;
        }
        if (KeyInput.firstInputText("\u001b") !== "") {
            console.error("firstInputText should drop Escape");
            failures++;
        }

        if (failures > 0)
            console.error(failures + " failure(s)");
        else
            console.log("all key input checks passed");

        Qt.exit(failures > 0 ? 1 : 0);
    }
}
