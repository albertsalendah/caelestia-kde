pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services
import qs.modules.nexus.common

ColumnLayout {
    id: root

    required property ListModel libraryModel
    required property Item dragLayer
    required property var categoryOrder
    required property var categoryMetaFn
    required property var metaFn
    required property bool isGlobalDragging
    required property string globalDragCompId
    required property string globalDragSourceList
    required property string globalDragHoveredList
    required property real globalDragY
    required property bool libraryDropSettling
    required property string libraryDropCompId
    required property real libraryDropY
    required property real activeRowWidth

    property string selectedCategory: "all"
    property int modelRev: 0

    readonly property real cardWidth: Math.max(0, Math.floor((sectionsContainer.width - Tokens.padding.medium * 2 - Tokens.spacing.small) / 2))
    readonly property string focusCompId: (root.isGlobalDragging && root.globalDragSourceList !== "library") ? root.globalDragCompId : (root.libraryDropSettling ? root.libraryDropCompId : "")
    readonly property real focusY: (root.isGlobalDragging && root.globalDragSourceList !== "library") ? root.globalDragY : root.libraryDropY
    readonly property bool incomingDrag: root.focusCompId.length > 0
    readonly property string incomingCategory: root.incomingDrag ? (root.metaFn(root.focusCompId)?.category ?? "utilities") : ""
    readonly property real incomingTopOffset: {
        if (!root.incomingDrag)
            return 0;
        const restingTop = root.mapToItem(root.dragLayer, 0, filterBar.y + filterBar.height + root.spacing).y;
        const desired = (root.focusY + 25) - restingTop - sectionsColumn.implicitHeight / 2 - Tokens.padding.medium;
        return Math.max(0, desired);
    }

    readonly property var libraryItems: {
        const _ = root.modelRev;
        const list = [];
        for (let i = 0; i < root.libraryModel.count; i++) {
            const entry = root.libraryModel.get(i);
            if (!entry || entry.isPlaceholder)
                continue;
            const meta = root.metaFn(entry.compId);
            list.push({
                compId: entry.compId,
                category: meta?.category ?? "utilities",
                name: meta?.name ?? entry.compId,
                icon: meta?.icon ?? "widgets",
                available: meta?.available ?? true,
                unavailableText: meta?.unavailableText ?? ""
            });
        }
        return list;
    }

    readonly property var categoryBuckets: {
        const buckets = {};
        for (const item of root.libraryItems) {
            if (!buckets[item.category])
                buckets[item.category] = [];
            buckets[item.category].push(item);
        }
        return buckets;
    }

    readonly property var availableTabs: {
        const tabs = [root.categoryMetaFn("all")];
        for (const key of root.categoryOrder) {
            if (key === "all")
                continue;
            if ((root.categoryBuckets[key]?.length ?? 0) > 0)
                tabs.push(root.categoryMetaFn(key));
        }
        return tabs;
    }

    readonly property var sectionCategories: {
        const list = [];
        for (const key of root.categoryOrder) {
            if (key !== "all")
                list.push(key);
        }
        return list;
    }

    readonly property bool dropOverlayActive: libDropArea.containsDrag && root.isGlobalDragging && root.globalDragSourceList !== "library"

    signal resetRequested()
    signal moveToZoneRequested(string compId, string zone)
    signal dragStarted(string compId)
    signal dragActivated()
    signal dragFinished(Item dragItem)
    signal dragCanceled(Item dragItem)
    signal dropHovered()

    onAvailableTabsChanged: {
        if (root.selectedCategory !== "all" && !(root.categoryBuckets[root.selectedCategory]?.length > 0))
            root.selectedCategory = "all";
    }

    spacing: Tokens.spacing.medium

    Connections {
        target: root.libraryModel

        onCountChanged: root.modelRev++
        onRowsInserted: root.modelRev++
        onRowsRemoved: root.modelRev++
        onModelReset: root.modelRev++
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.small

                StyledText {
                    text: qsTr("Library")
                    font: Tokens.font.title.small
                    color: Colours.palette.m3onSurface
                }

                StyledRect {
                    implicitWidth: countText.implicitWidth + Tokens.padding.small * 2
                    implicitHeight: countText.implicitHeight + 4
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3secondaryContainer

                    Behavior on implicitWidth {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }

                    StyledText {
                        id: countText

                        anchors.centerIn: parent
                        text: root.libraryItems.length.toString()
                        font: Tokens.font.label.small
                        color: Colours.palette.m3onSecondaryContainer
                    }
                }
            }

            StyledText {
                Layout.fillWidth: true
                text: qsTr("Categorized components ready to add")
                font: Tokens.font.body.small
                color: Colours.palette.m3onSurfaceVariant
                elide: Text.ElideRight
            }
        }

        TextButton {
            text: qsTr("RESET")
            type: TextButton.Filled
            ToolTip.text: qsTr("Restore the default taskbar component layout")
            ToolTip.visible: hovered
            onClicked: root.resetRequested()
        }
    }

    StyledRect {
        id: filterBar

        Layout.fillWidth: true
        Layout.minimumWidth: 0
        implicitHeight: filterRow.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: Colours.palette.m3surfaceContainerLow
        opacity: root.libraryItems.length > 0 ? 1.0 : 0.0
        scale: root.libraryItems.length > 0 ? 1.0 : 0.96
        visible: opacity > 0

        Behavior on opacity {
            Anim {
                type: Anim.FastEffects
            }
        }

        Behavior on scale {
            Anim {
                type: Anim.FastSpatial
            }
        }

        Flickable {
            id: filterFlick

            anchors.fill: parent
            anchors.margins: Tokens.padding.small
            contentWidth: filterRow.width
            contentHeight: filterRow.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Item {
                width: Math.max(filterFlick.width, filterRow.width)
                height: filterRow.height

                StyledRect {
                    id: activePill

                    readonly property Item activeTab: {
                        const _ = root.selectedCategory;
                        const __ = root.modelRev;
                        for (let i = 0; i < filterRow.children.length; i++) {
                            const child = filterRow.children[i];
                            if (child && child.tabKey === root.selectedCategory)
                                return child;
                        }
                        return null;
                    }

                    x: activeTab ? activeTab.x : 0
                    y: 0
                    width: activeTab ? activeTab.width : 0
                    height: filterRow.height
                    radius: Tokens.rounding.full
                    color: Colours.palette.m3primaryContainer
                    visible: width > 0

                    Behavior on x {
                        Anim {
                            type: Anim.DefaultSpatial
                        }
                    }

                    Behavior on width {
                        Anim {
                            type: Anim.DefaultSpatial
                        }
                    }
                }

                Row {
                    id: filterRow

                    spacing: Tokens.spacing.extraSmall

                    Repeater {
                        model: root.availableTabs

                        delegate: Item {
                            id: tabItem

                            required property var modelData
                            readonly property string tabKey: modelData.key
                            readonly property bool selected: root.selectedCategory === tabKey

                            implicitWidth: tabContent.implicitWidth + Tokens.padding.medium * 2
                            implicitHeight: tabContent.implicitHeight + Tokens.padding.small * 2
                            width: implicitWidth
                            height: implicitHeight

                            StateLayer {
                                anchors.fill: parent
                                radius: Tokens.rounding.full
                                color: tabItem.selected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                                onClicked: root.selectedCategory = tabItem.tabKey
                            }

                            RowLayout {
                                id: tabContent

                                anchors.centerIn: parent
                                spacing: Tokens.spacing.extraSmall

                                MaterialIcon {
                                    text: tabItem.modelData.icon
                                    color: tabItem.selected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                                }

                                StyledText {
                                    text: tabItem.modelData.label
                                    font: Tokens.font.label.medium
                                    color: tabItem.selected ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    StyledRect {
        id: sectionsContainer

        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.topMargin: root.incomingTopOffset
        implicitHeight: Math.max(root.incomingDrag ? 0 : 160, sectionsColumn.implicitHeight + Tokens.padding.medium * 2)
        radius: Tokens.rounding.large
        color: root.dropOverlayActive ? Qt.alpha(Colours.palette.m3primaryContainer, 0.25) : Colours.palette.m3surfaceContainerLowest
        border.width: root.dropOverlayActive ? 2 : 1
        border.color: root.dropOverlayActive ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3outlineVariant, 0.35)

        Behavior on Layout.topMargin {
            Anim {
                type: Anim.FastSpatial
            }
        }

        Behavior on implicitHeight {
            enabled: root.incomingDrag

            Anim {
                type: Anim.FastSpatial
            }
        }

        Behavior on border.color {
            Anim {
                type: Anim.FastEffects
            }
        }

        DropArea {
            id: libDropArea

            anchors.fill: parent
            keys: ["component"]

            onEntered: drag => {
                if (drag.source)
                    root.dropHovered();
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: Tokens.spacing.small
            opacity: (root.libraryItems.length === 0 && !root.incomingDrag) ? 1.0 : 0.0
            scale: (root.libraryItems.length === 0 && !root.incomingDrag) ? 1.0 : 0.92
            visible: opacity > 0

            Behavior on opacity {
                Anim {
                    type: Anim.FastEffects
                }
            }

            Behavior on scale {
                Anim {
                    type: Anim.FastSpatial
                }
            }

            StyledRect {
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: 44
                implicitHeight: 44
                radius: Tokens.rounding.full
                color: Colours.palette.m3surfaceContainerHigh

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "check_circle"
                    color: Colours.palette.m3primary
                }
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: qsTr("All components active")
                font: Tokens.font.label.large
                color: Colours.palette.m3onSurfaceVariant
            }
        }

        ColumnLayout {
            id: sectionsColumn

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Tokens.padding.medium
            spacing: Tokens.spacing.large

            Repeater {
                model: root.sectionCategories

                delegate: StyledRect {
                    id: sectionBox

                    required property string modelData
                    readonly property var sectionMeta: root.categoryMetaFn(modelData)
                    readonly property bool isTargetCategory: root.incomingDrag && modelData === root.incomingCategory
                    readonly property var sectionItems: {
                        const base = (root.categoryBuckets[modelData] ?? []).slice();
                        if (isTargetCategory && root.dropOverlayActive) {
                            const meta = root.metaFn(root.globalDragCompId);
                            base.push({
                                compId: root.globalDragCompId,
                                category: modelData,
                                name: meta?.name ?? root.globalDragCompId,
                                icon: meta?.icon ?? "widgets",
                                available: meta?.available ?? true,
                                unavailableText: meta?.unavailableText ?? "",
                                isDropPreview: true
                            });
                        }
                        return base;
                    }
                    readonly property bool sectionVisible: root.incomingDrag ? isTargetCategory : (sectionItems.length > 0 && (root.selectedCategory === "all" || root.selectedCategory === modelData))

                    Layout.fillWidth: true
                    visible: sectionVisible
                    implicitHeight: sectionVisible ? (sectionCol.implicitHeight + (isTargetCategory ? Tokens.padding.medium * 2 : 0)) : 0
                    radius: Tokens.rounding.large
                    color: (isTargetCategory && root.dropOverlayActive) ? Qt.alpha(Colours.palette.m3primaryContainer, 0.25) : "transparent"
                    border.width: (isTargetCategory && root.dropOverlayActive) ? 1.5 : 0
                    border.color: Colours.palette.m3primary
                    scale: (isTargetCategory && root.dropOverlayActive) ? 1.03 : (isTargetCategory ? 1.01 : 1.0)

                    Behavior on scale {
                        Anim {
                            type: Anim.FastSpatial
                        }
                    }

                    Behavior on border.color {
                        Anim {
                            type: Anim.FastEffects
                        }
                    }

                    ColumnLayout {
                        id: sectionCol

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: sectionBox.isTargetCategory ? Tokens.padding.medium : 0
                        spacing: Tokens.spacing.small

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Tokens.spacing.small

                            MaterialIcon {
                                text: sectionBox.sectionMeta.icon
                                color: Colours.palette.m3primary
                            }

                            StyledText {
                                text: sectionBox.sectionMeta.label
                                font: Tokens.font.title.small
                                color: Colours.palette.m3onSurface
                            }

                            StyledRect {
                                implicitWidth: secCount.implicitWidth + Tokens.padding.small * 2
                                implicitHeight: secCount.implicitHeight + 2
                                radius: Tokens.rounding.full
                                color: Colours.palette.m3surfaceContainerHigh

                                StyledText {
                                    id: secCount

                                    anchors.centerIn: parent
                                    text: sectionBox.sectionItems.length.toString()
                                    font: Tokens.font.label.small
                                    color: Colours.palette.m3onSurfaceVariant
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                            }
                        }

                        Grid {
                            id: cardGrid

                            Layout.fillWidth: true
                            columns: 2
                            columnSpacing: Tokens.spacing.small
                            rowSpacing: Tokens.spacing.small

                            Repeater {
                                model: sectionBox.sectionItems

                                delegate: LibraryCard {
                                    required property var modelData

                                    compId: modelData.compId
                                    cardName: modelData.name
                                    cardIcon: modelData.icon
                                    available: modelData.available
                                    unavailableText: modelData.unavailableText
                                    isDropPreview: modelData.isDropPreview ?? false
                                    width: Math.max(0, Math.floor((cardGrid.width - cardGrid.columnSpacing) / 2))
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component LibraryCard: Item {
        id: cardWrapper

        required property string compId
        required property string cardName
        required property string cardIcon
        required property bool available
        required property string unavailableText
        property bool isDropPreview: false

        readonly property string sourceList: "library"
        property real dragStartX: 0
        property real dragStartY: 0

        height: 54

        Item {
            id: cardSurface

            readonly property bool morphToActive: cardDragArea.drag.active && root.globalDragHoveredList !== "library"

            width: cardWrapper.width
            height: cardWrapper.height
            scale: cardDragArea.containsPress ? 0.98 : (cardDragArea.containsMouse ? 1.02 : 1.0)
            Drag.active: cardDragArea.drag.active
            Drag.source: cardWrapper
            Drag.hotSpot.x: width / 2
            Drag.hotSpot.y: height / 2
            Drag.keys: ["component"]

            states: State {
                when: cardDragArea.drag.active

                ParentChange {
                    target: cardSurface
                    parent: root.dragLayer
                    x: cardWrapper.dragStartX
                    y: cardWrapper.dragStartY
                }

                PropertyChanges {
                    cardSurface.scale: NexusStyle.dragScale
                }
            }

            Behavior on scale {
                Anim {
                    type: Anim.FastSpatial
                }
            }

            StyledRect {
                id: cardVisual

                anchors.centerIn: parent
                width: (cardSurface.morphToActive && root.activeRowWidth > 0) ? root.activeRowWidth : cardSurface.width
                height: cardSurface.morphToActive ? 50 : cardSurface.height
                radius: cardSurface.morphToActive ? Tokens.rounding.medium : Tokens.rounding.large
                color: cardWrapper.isDropPreview ? Qt.alpha(Colours.palette.m3primaryContainer, 0.45) : (cardDragArea.containsMouse ? Colours.palette.m3surfaceContainerHigh : Colours.palette.m3surfaceContainer)
                border.width: cardWrapper.isDropPreview ? 1.5 : 1
                border.color: cardWrapper.isDropPreview ? Colours.palette.m3primary : (cardDragArea.containsMouse ? Qt.alpha(Colours.palette.m3primary, 0.45) : Qt.alpha(Colours.palette.m3outlineVariant, 0.25))
                opacity: cardWrapper.isDropPreview ? 0.9 : (cardWrapper.available ? 1.0 : 0.65)

                Behavior on width {
                    Anim {
                        type: Anim.FastSpatial
                    }
                }

                Behavior on height {
                    Anim {
                        type: Anim.FastSpatial
                    }
                }

                Behavior on radius {
                    Anim {
                        type: Anim.FastSpatial
                    }
                }

                Behavior on opacity {
                    Anim {
                        type: Anim.FastEffects
                    }
                }

                Behavior on border.color {
                    Anim {
                        type: Anim.FastEffects
                    }
                }
            }

            MouseArea {
                id: cardDragArea

                anchors.fill: parent
                hoverEnabled: true
                drag.target: cardSurface
                drag.axis: Drag.XAndYAxis
                preventStealing: true
                cursorShape: Qt.PointingHandCursor

                onPressed: {
                    const start = cardSurface.mapToItem(root.dragLayer, 0, 0);
                    cardWrapper.dragStartX = start.x;
                    cardWrapper.dragStartY = start.y;
                    root.dragStarted(cardWrapper.compId);
                }

                onPositionChanged: {
                    if (cardDragArea.drag.active)
                        root.dragActivated();
                }

                onReleased: root.dragFinished(cardSurface)
                onCanceled: root.dragCanceled(cardSurface)
            }

            RowLayout {
                anchors.fill: cardVisual
                anchors.margins: Tokens.padding.small
                spacing: Tokens.spacing.small

                StyledRect {
                    implicitWidth: 32
                    implicitHeight: 32
                    radius: Tokens.rounding.medium
                    color: cardDragArea.containsMouse ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHighest

                    MaterialIcon {
                        anchors.centerIn: parent
                        text: cardWrapper.cardIcon
                        color: cardDragArea.containsMouse ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurface
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    StyledText {
                        Layout.fillWidth: true
                        text: cardWrapper.cardName
                        font: Tokens.font.label.medium
                        color: Colours.palette.m3onSurface
                        elide: Text.ElideRight
                    }

                    StyledText {
                        Layout.fillWidth: true
                        visible: !cardWrapper.available
                        text: qsTr("Not Available")
                        font: Tokens.font.body.small
                        color: Colours.palette.m3error
                        elide: Text.ElideRight
                    }
                }

                IconButton {
                    implicitWidth: 28
                    implicitHeight: 28
                    visible: !cardWrapper.isDropPreview
                    icon: "add"
                    type: IconButton.Text
                    ToolTip.text: qsTr("Add to right zone")
                    ToolTip.visible: hovered
                    onClicked: root.moveToZoneRequested(cardWrapper.compId, "right")
                }
            }
        }
    }
}
