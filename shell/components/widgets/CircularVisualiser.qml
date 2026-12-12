pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

Item {
    id: root

    property bool active: true
    property int barCount: GlobalConfig.services.visualiserBars
    property var shape: null
    property real baseRadius: 0
    property real spacing: Tokens.spacing.medium
    property real maxMagnitude: 0
    property color barColor: Colours.palette.m3primary
    property real strokeWidth: 360 / Math.max(1, barCount) - Tokens.spacing.small / 4

    readonly property real centerX: width / 2
    readonly property real centerY: height / 2

    ServiceRef {
        service: root.active ? Audio.cava : null
    }

    Shape {
        anchors.fill: parent
        asynchronous: true
        preferredRendererType: Shape.CurveRenderer
        data: bars.instances
    }

    Variants {
        id: bars

        model: root.visible ? Array.from({
            length: root.barCount
        }, (_, i) => i) : []

        ShapePath {
            id: bar

            required property int modelData

            readonly property real value: {
                const values = Audio.cava?.values ?? [];
                if (values.length === 0)
                    return 1e-2;
                const idx = Math.floor(modelData * values.length / root.barCount);
                return Math.max(1e-2, Math.min(1, values[idx] ?? 0));
            }
            readonly property real angle: modelData * 2 * Math.PI / root.barCount
            readonly property real dist: shapeEdgeDist + value * root.maxMagnitude
            readonly property real shapeEdgeDist: {
                if (root.shape) {
                    root.shape.rotation;
                    return root.shape.distanceAtAngle(modelData * 360 / root.barCount + 90) + root.spacing + strokeWidth / 2;
                }
                return root.baseRadius + strokeWidth / 2;
            }
            readonly property real cos: Math.cos(angle)
            readonly property real sin: Math.sin(angle)

            asynchronous: true
            capStyle: root.Tokens.rounding.scale === 0 ? ShapePath.SquareCap : ShapePath.RoundCap
            strokeWidth: root.strokeWidth
            strokeColor: root.barColor

            startX: root.centerX + shapeEdgeDist * cos
            startY: root.centerY + shapeEdgeDist * sin

            PathLine {
                x: root.centerX + bar.dist * bar.cos
                y: root.centerY + bar.dist * bar.sin
            }

            Behavior on strokeColor {
                CAnim {}
            }
        }
    }
}
