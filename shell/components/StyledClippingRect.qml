import QtQuick

ClipRect {
    id: root

    property alias border: borderRect.border

    color: "transparent"

    // Inside the masked content so the border follows the rounded corners.
    Rectangle {
        id: borderRect

        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        z: 1
    }
}
