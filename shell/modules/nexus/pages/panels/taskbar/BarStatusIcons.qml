pragma ComponentBehavior: Bound

import QtQuick.Layouts
import Caelestia.Config
import qs.modules.nexus.common

PageBase {
    id: root

    title: qsTr("Status icons")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: qsTr("Layout")
        }

        NavRow {
            first: true
            last: true
            icon: "reorder"
            label: qsTr("Toggle & rearrange")
            status: qsTr("Rearranging moved to Toggle & rearrange")
            onClicked: root.nState.openSubPage("barComponents")
        }

        SectionHeader {
            text: qsTr("Network")
        }

        ToggleRow {
            Layout.fillWidth: true
            first: true
            last: true
            text: qsTr("Wi-Fi")
            subtext: qsTr("Show the Wi-Fi icon alongside the network icon")
            reset: ({ node: GlobalConfig.bar.status, setting: "showWifi" })
            checked: Config.bar.status.showWifi
            onToggled: GlobalConfig.bar.status.showWifi = checked
        }
    }
}
