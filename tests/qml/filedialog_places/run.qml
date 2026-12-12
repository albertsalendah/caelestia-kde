import QtQuick
import "../../../shell/components/filedialog/userdirs.js" as UserDirs

QtObject {
    Component.onCompleted: {
        const home = "/home/user";

        let failures = 0;
        function expect(name, actual, wanted) {
            if (actual !== wanted) {
                console.error(name + ": got " + JSON.stringify(actual) + ", expected " + JSON.stringify(wanted));
                failures++;
            }
        }

        expect("localized name", UserDirs.nameForPath(home + "/Descargas", home, "Downloads"), "Descargas");
        expect("english name", UserDirs.nameForPath(home + "/Downloads", home, "Downloads"), "Downloads");
        expect("trailing slash", UserDirs.nameForPath(home + "/Imágenes/", home, "Pictures"), "Imágenes");
        expect("nested dir keeps its basename", UserDirs.nameForPath(home + "/Fotos/Cosas", home, "Pictures"), "Fotos/Cosas");
        expect("outside home falls back", UserDirs.nameForPath("/mnt/disk/Photos", home, "Pictures"), "Pictures");
        expect("home itself falls back", UserDirs.nameForPath(home + "/", home, "Pictures"), "Pictures");
        expect("empty path falls back", UserDirs.nameForPath("", home, "Pictures"), "Pictures");
        expect("null path falls back", UserDirs.nameForPath(null, home, "Pictures"), "Pictures");
        expect("missing home falls back", UserDirs.nameForPath(home + "/Descargas", "", "Downloads"), "Downloads");

        if (failures > 0)
            console.error(failures + " failure(s)");
        else
            console.log("all XDG user dir checks passed");

        Qt.exit(failures > 0 ? 1 : 0);
    }
}
