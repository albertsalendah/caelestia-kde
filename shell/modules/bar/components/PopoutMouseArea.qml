pragma ComponentBehavior: Bound

import QtQuick

MouseArea {
    id: root

    required property Item target
    required property var popouts
    required property bool isHorizontal
    required property string popoutName
    property string contextName: ""

    anchors.fill: parent
    acceptedButtons: contextName ? (Qt.LeftButton | Qt.RightButton) : Qt.LeftButton
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => {
        if (!root.popouts)
            return;
        if (mouse.button === Qt.LeftButton && root.popouts.hasCurrent && root.popouts.currentName === root.popoutName) {
            root.popouts.hasCurrent = false;
            mouse.accepted = true;
            return;
        }
        root.popouts.currentName = mouse.button === Qt.RightButton && root.contextName ? root.contextName : root.popoutName;
        root.popouts.currentCenter = root.isHorizontal
            ? root.target.mapToItem(null, root.target.implicitWidth / 2, 0).x
            : (root.target.mapToItem(null, 0, root.target.implicitHeight / 2).y ?? 0);
        root.popouts.hasCurrent = true;
        if (mouse.button === Qt.LeftButton)
            root.popouts.staysOpen = true;
        mouse.accepted = true;
    }
}
