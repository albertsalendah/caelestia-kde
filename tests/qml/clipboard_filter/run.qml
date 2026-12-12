import QtQuick
import "../../../shell/modules/clipboard/filter.js" as Filter

QtObject {
    Component.onCompleted: {
        const entries = [
            { preview: "echo hello", isPinned: false },
            { preview: "Some Long Paragraph About QML", isPinned: true },
            { preview: "", isPinned: false },
            { preview: null, isPinned: false }
        ];

        let failures = 0;
        function expect(name, actual, wanted) {
            if (JSON.stringify(actual) !== JSON.stringify(wanted)) {
                console.error(name + ": got " + JSON.stringify(actual) + ", expected " + JSON.stringify(wanted));
                failures++;
            }
        }

        expect("empty query keeps everything", Filter.filterEntries(entries, "").length, 4);
        expect("blank query keeps everything", Filter.filterEntries(entries, "   ").length, 4);
        expect("case-insensitive match", Filter.filterEntries(entries, "QML").map(e => e.preview), ["Some Long Paragraph About QML"]);
        expect("multi-word substring", Filter.filterEntries(entries, "paragraph about").map(e => e.preview), ["Some Long Paragraph About QML"]);
        expect("works from the middle", Filter.filterEntries(entries, "hello").map(e => e.preview), ["echo hello"]);
        expect("no match", Filter.filterEntries(entries, "nothing here").length, 0);
        expect("null query keeps everything", Filter.filterEntries(entries, null).length, 4);
        expect("null entries", Filter.filterEntries(null, "x").length, 0);

        if (failures > 0)
            console.error(failures + " failure(s)");
        else
            console.log("all clipboard filter checks passed");

        Qt.exit(failures > 0 ? 1 : 0);
    }
}
