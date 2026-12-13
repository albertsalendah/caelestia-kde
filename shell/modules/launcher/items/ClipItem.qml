import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia
import Caelestia.Config
import qs.components
import qs.components.images
import qs.services
import qs.modules.launcher.services
import "../../../utils/scripts/clipfiles.js" as ClipFiles

Item {
    id: root

    required property var modelData
    required property var list

    readonly property bool isPinned: root.modelData?.isPinned ?? false
    readonly property bool isImage: root.modelData?.isImage ?? false
    // cliphist cuts its preview, so a copied-files clip is read in full when it can be (a pinned
    // clip has no cliphist entry to read).
    property string fullText: ""
    readonly property bool isFiles: !root.isImage && ClipFiles.isFileClip(root.modelData?.preview ?? "")
    readonly property var fileEntries: root.isFiles ? ClipFiles.fileEntries(root.fullText.length > 0 ? root.fullText : (root.modelData?.preview ?? "")) : []
    readonly property int maxChips: 50
    readonly property real stripRoom: Math.max(0, filesFlick.contentWidth - filesFlick.width)

    function activate(): void {
        if (!root.modelData)
            return;
        root.list.visibilities.launcher = false;
        const preview = root.modelData.preview.length > 30 ? root.modelData.preview.slice(0, 30) + "..." : root.modelData.preview;

        if (root.isPinned)
            Clipboard.copyPinned(root.modelData.pinId);
        else
            Quickshell.execDetached(["sh", "-c", "cliphist decode " + root.modelData.id + " | wl-copy"]);

        if (GlobalConfig.utilities.toasts.clipboardChanged)
            Toaster.toast(qsTr("Copied to clipboard"), preview, "content_paste");
    }

    function refresh(): void {
        root.fullText = "";
        root.updateImage();
        if (root.isFiles && !root.isPinned)
            decodeProc.exec(["cliphist", "decode", String(root.modelData.id)]);
    }

    function updateImage(): void {
        if (!root.modelData?.isImage) {
            imagePreview.imagePath = "";
            return;
        }

        if (root.isPinned) {
            imagePreview.imagePath = root.modelData.imagePath ?? "";
            return;
        }

        // If already cached on disk, display immediately; otherwise wait for imageReady
        if (Clipboard.isImageCached(root.modelData.id)) {
            imagePreview.imagePath = Clipboard.getImagePath(root.modelData.id);
        } else {
            imagePreview.imagePath = "";
        }
    }
    implicitHeight: root.isImage ? Tokens.sizes.launcher.itemHeight * 2 : root.isFiles ? Math.max(Tokens.sizes.launcher.itemHeight, 44 + Tokens.padding.small * 2) : Tokens.sizes.launcher.itemHeight
    anchors.left: parent?.left
    anchors.right: parent?.right

    onModelDataChanged: refresh()
    Component.onCompleted: refresh()

    Process {
        id: decodeProc

        stdout: StdioCollector {
            onStreamFinished: root.fullText = text
        }
    }

    // Dragging a file strip sideways moves it. The handler sits beside the click layer and takes
    // the drag over from it, which also stops that drag from counting as a click.
    DragHandler {
        id: stripDrag

        property real startX: 0

        target: null
        enabled: root.isFiles && root.stripRoom > 0
        xAxis.enabled: true
        yAxis.enabled: false
        onActiveChanged: {
            if (active)
                startX = filesFlick.contentX;
        }
        onTranslationChanged: {
            if (active)
                filesFlick.contentX = Math.max(0, Math.min(root.stripRoom, startX - translation.x));
        }
    }

    Connections {
        function onImageReady(id: int, path: string): void {
            if (root.modelData?.isImage && id === root.modelData.id)
                imagePreview.imagePath = path;
        }

        target: Clipboard
    }

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: root.activate()
        onWheel: wheel => {
            // The wheel moves a file strip that overflows. At either end, and on every other kind
            // of row, the step goes on to the list.
            const next = ClipFiles.scrollStrip(filesFlick.contentX, root.stripRoom, ClipFiles.wheelDelta(wheel.angleDelta.x, wheel.angleDelta.y));
            if (!root.isFiles || next < 0) {
                wheel.accepted = false;
                return;
            }
            filesFlick.contentX = next;
        }
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        anchors.margins: Tokens.padding.small

        MaterialIcon {
            id: icon

            text: root.isImage ? "image" : root.isFiles ? (root.fileEntries.length > 1 ? "file_copy" : ClipFiles.iconFor(root.fileEntries[0]?.kind ?? "file")) : "content_paste"
            fontStyle: Tokens.font.icon.builders.large.scale(1.3).build()

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
        }

        Item {
            id: imagePreview

            property string imagePath: ""

            width: (root.modelData?.isImage ?? false) ? 120 : 0
            height: (root.modelData?.isImage ?? false) ? 80 : 0
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: icon.right
            anchors.leftMargin: (root.modelData?.isImage ?? false) ? Tokens.spacing.medium : 0
            visible: root.modelData?.isImage ?? false

            CachingImage {
                anchors.fill: parent
                path: imagePreview.imagePath
            }
        }

        StyledText {
            anchors.left: icon.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: pinIcon.left
            anchors.rightMargin: Tokens.spacing.small
            anchors.verticalCenter: parent.verticalCenter

            text: root.modelData?.preview ?? ""
            font: Tokens.font.body.medium
            elide: Text.ElideRight
            visible: !root.isImage && !root.isFiles
        }

        // Copied files: one chip per file, in a strip that moves sideways.
        Item {
            anchors.left: icon.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: pinIcon.left
            anchors.rightMargin: Tokens.spacing.small
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            visible: root.isFiles
            clip: true

            Flickable {
                id: filesFlick

                anchors.fill: parent
                interactive: false
                boundsBehavior: Flickable.StopAtBounds
                contentWidth: chipRow.implicitWidth
                contentHeight: height

                Row {
                    id: chipRow

                    height: filesFlick.height
                    spacing: Tokens.spacing.small

                    Repeater {
                        model: root.fileEntries.slice(0, root.maxChips)

                        delegate: StyledRect {
                            id: chip

                            required property var modelData

                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: chipLayout.implicitWidth + Tokens.padding.small * 2
                            implicitHeight: 44
                            radius: Tokens.rounding.small
                            color: Colours.tPalette.m3surfaceContainerHigh

                            RowLayout {
                                id: chipLayout

                                anchors.centerIn: parent
                                spacing: Tokens.spacing.small

                                FileThumb {
                                    entry: chip.modelData
                                    side: 32
                                }

                                StyledText {
                                    Layout.preferredWidth: Math.min(implicitWidth, 130)
                                    text: chip.modelData.name
                                    elide: Text.ElideRight
                                    font: Tokens.font.body.small
                                }
                            }
                        }
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.fileEntries.length > root.maxChips
                        text: qsTr("+%1 more").arg(root.fileEntries.length - root.maxChips)
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.small
                    }
                }
            }
        }

        StateLayer {
            id: pinIcon

            anchors.fill: undefined
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            width: 32
            height: 32
            radius: Tokens.rounding.full

            onClicked: {
                if (!root.modelData)
                    return;
                if (root.isPinned)
                    Clipboard.unpin(root.modelData.pinId);
                else
                    Clipboard.pin(root.modelData.id);
            }

            MaterialIcon {
                anchors.centerIn: parent
                text: root.isPinned ? "keep" : "keep_off"
                fill: root.isPinned ? 1 : 0
                color: pinIcon.containsMouse ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant

                Behavior on color {
                    CAnim {}
                }
            }
        }
    }

    // One copied file: the picture itself for an image, the file manager's cached preview for a
    // video (freedesktop thumbnail cache, named by the md5 of the file's URL), and an icon for the
    // kind of file when there is none.
    component FileThumb: Item {
        id: thumb

        required property var entry
        required property real side
        property int attempt: 0

        readonly property string cacheDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/thumbnails"
        readonly property string cacheName: Qt.md5(entry.url) + ".png"
        readonly property string source: {
            if (entry.kind === "image")
                return entry.url;
            if (entry.kind !== "video")
                return "";
            if (attempt === 0)
                return "file://" + cacheDir + "/large/" + cacheName;
            if (attempt === 1)
                return "file://" + cacheDir + "/normal/" + cacheName;
            return "";
        }

        implicitWidth: side
        implicitHeight: side

        StyledRect {
            anchors.fill: parent
            radius: Tokens.rounding.small
            color: Colours.tPalette.m3surfaceContainer
            clip: true

            Image {
                id: thumbImage

                anchors.fill: parent
                source: thumb.source
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(thumb.side * 2, thumb.side * 2)
                visible: status === Image.Ready
                onStatusChanged: {
                    // A video with no cached preview there falls through to the next size and then to the icon.
                    if (status === Image.Error && thumb.entry.kind === "video")
                        thumb.attempt++;
                }
            }

            MaterialIcon {
                anchors.centerIn: parent
                visible: thumbImage.status !== Image.Ready
                text: ClipFiles.iconFor(thumb.entry.kind)
                color: Colours.palette.m3onSurfaceVariant
            }
        }
    }
}
