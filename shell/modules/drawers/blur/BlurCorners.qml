import QtQuick
import Quickshell
import Caelestia.Config

Region {
    required property string vAnchor
    required property string hAnchor
    required property int blurQuality
    required property real inLeft
    required property real inRight
    required property real inTop
    required property real inBottom
    required property real rTop
    required property real rBottom
    required property real rLeft
    required property real rRight

    property int steps: Math.max(1, blurQuality)

    // The strip geometry depends only on steps, so it is computed once here
    // instead of in every region binding on every animation frame.
    readonly property bool masked: GlobalConfig.appearance.blurMask
    readonly property var strips: {
        const active = [false], yo = [0], xVal = [1];
        for (let i = 1; i <= 100; ++i) {
            const m = Math.ceil(i * steps / 100);
            const prev = Math.ceil((i - 1) * steps / 100);
            active.push(m > prev);
            yo.push(m / steps);
            // Width at the strip's outer edge, so the steps cover the arc instead
            // of leaving notches inside it; the region snaps to whole pixels anyway.
            xVal.push(Math.sqrt(1 - Math.pow(prev / steps, 2)));
        }
        return { active, yo, xVal };
    }

    property real rTL: Math.min(rTop, rLeft)
    property real rTR: Math.min(rTop, rRight)
    property real rBL: Math.min(rBottom, rLeft)
    property real rBR: Math.min(rBottom, rRight)
    readonly property bool hasTL: masked && rTL >= 1
    readonly property bool hasTR: masked && rTR >= 1
    readonly property bool hasBL: masked && rBL >= 1
    readonly property bool hasBR: masked && rBR >= 1

    property real tlX: 0
    property real tlY: 0
    property real tlW: 1
    property real tlH: 1

    property real trX: -1
    property real trY: 0
    property real trW: 1
    property real trH: 1

    property real blX: 0
    property real blY: -1
    property real blW: 1
    property real blH: 1

    property real brX: -2
    property real brY: -2
    property real brW: 2
    property real brH: 2

    function isTL(i) { return hasTL && strips.active[i]; }
    function isTR(i) { return hasTR && strips.active[i]; }
    function isBL(i) { return hasBL && strips.active[i]; }
    function isBR(i) { return hasBR && strips.active[i]; }
    function getYo(i) { return strips.yo[i]; }
    function getXVal(i) { return strips.xVal[i]; }

    Region { x: isTL(1) ? inLeft - rTL * getXVal(1) + tlX : 0; y: isTL(1) ? inTop - rTL * getYo(1) + tlY : 0; width: isTL(1) ? rTL * getXVal(1) + tlW : 0; height: isTL(1) ? rTL * getYo(1) + tlH : 0 }
    Region { x: isTL(2) ? inLeft - rTL * getXVal(2) + tlX : 0; y: isTL(2) ? inTop - rTL * getYo(2) + tlY : 0; width: isTL(2) ? rTL * getXVal(2) + tlW : 0; height: isTL(2) ? rTL * getYo(2) + tlH : 0 }
    Region { x: isTL(3) ? inLeft - rTL * getXVal(3) + tlX : 0; y: isTL(3) ? inTop - rTL * getYo(3) + tlY : 0; width: isTL(3) ? rTL * getXVal(3) + tlW : 0; height: isTL(3) ? rTL * getYo(3) + tlH : 0 }
    Region { x: isTL(4) ? inLeft - rTL * getXVal(4) + tlX : 0; y: isTL(4) ? inTop - rTL * getYo(4) + tlY : 0; width: isTL(4) ? rTL * getXVal(4) + tlW : 0; height: isTL(4) ? rTL * getYo(4) + tlH : 0 }
    Region { x: isTL(5) ? inLeft - rTL * getXVal(5) + tlX : 0; y: isTL(5) ? inTop - rTL * getYo(5) + tlY : 0; width: isTL(5) ? rTL * getXVal(5) + tlW : 0; height: isTL(5) ? rTL * getYo(5) + tlH : 0 }
    Region { x: isTL(6) ? inLeft - rTL * getXVal(6) + tlX : 0; y: isTL(6) ? inTop - rTL * getYo(6) + tlY : 0; width: isTL(6) ? rTL * getXVal(6) + tlW : 0; height: isTL(6) ? rTL * getYo(6) + tlH : 0 }
    Region { x: isTL(7) ? inLeft - rTL * getXVal(7) + tlX : 0; y: isTL(7) ? inTop - rTL * getYo(7) + tlY : 0; width: isTL(7) ? rTL * getXVal(7) + tlW : 0; height: isTL(7) ? rTL * getYo(7) + tlH : 0 }
    Region { x: isTL(8) ? inLeft - rTL * getXVal(8) + tlX : 0; y: isTL(8) ? inTop - rTL * getYo(8) + tlY : 0; width: isTL(8) ? rTL * getXVal(8) + tlW : 0; height: isTL(8) ? rTL * getYo(8) + tlH : 0 }
    Region { x: isTL(9) ? inLeft - rTL * getXVal(9) + tlX : 0; y: isTL(9) ? inTop - rTL * getYo(9) + tlY : 0; width: isTL(9) ? rTL * getXVal(9) + tlW : 0; height: isTL(9) ? rTL * getYo(9) + tlH : 0 }
    Region { x: isTL(10) ? inLeft - rTL * getXVal(10) + tlX : 0; y: isTL(10) ? inTop - rTL * getYo(10) + tlY : 0; width: isTL(10) ? rTL * getXVal(10) + tlW : 0; height: isTL(10) ? rTL * getYo(10) + tlH : 0 }
    Region { x: isTL(11) ? inLeft - rTL * getXVal(11) + tlX : 0; y: isTL(11) ? inTop - rTL * getYo(11) + tlY : 0; width: isTL(11) ? rTL * getXVal(11) + tlW : 0; height: isTL(11) ? rTL * getYo(11) + tlH : 0 }
    Region { x: isTL(12) ? inLeft - rTL * getXVal(12) + tlX : 0; y: isTL(12) ? inTop - rTL * getYo(12) + tlY : 0; width: isTL(12) ? rTL * getXVal(12) + tlW : 0; height: isTL(12) ? rTL * getYo(12) + tlH : 0 }
    Region { x: isTL(13) ? inLeft - rTL * getXVal(13) + tlX : 0; y: isTL(13) ? inTop - rTL * getYo(13) + tlY : 0; width: isTL(13) ? rTL * getXVal(13) + tlW : 0; height: isTL(13) ? rTL * getYo(13) + tlH : 0 }
    Region { x: isTL(14) ? inLeft - rTL * getXVal(14) + tlX : 0; y: isTL(14) ? inTop - rTL * getYo(14) + tlY : 0; width: isTL(14) ? rTL * getXVal(14) + tlW : 0; height: isTL(14) ? rTL * getYo(14) + tlH : 0 }
    Region { x: isTL(15) ? inLeft - rTL * getXVal(15) + tlX : 0; y: isTL(15) ? inTop - rTL * getYo(15) + tlY : 0; width: isTL(15) ? rTL * getXVal(15) + tlW : 0; height: isTL(15) ? rTL * getYo(15) + tlH : 0 }
    Region { x: isTL(16) ? inLeft - rTL * getXVal(16) + tlX : 0; y: isTL(16) ? inTop - rTL * getYo(16) + tlY : 0; width: isTL(16) ? rTL * getXVal(16) + tlW : 0; height: isTL(16) ? rTL * getYo(16) + tlH : 0 }
    Region { x: isTL(17) ? inLeft - rTL * getXVal(17) + tlX : 0; y: isTL(17) ? inTop - rTL * getYo(17) + tlY : 0; width: isTL(17) ? rTL * getXVal(17) + tlW : 0; height: isTL(17) ? rTL * getYo(17) + tlH : 0 }
    Region { x: isTL(18) ? inLeft - rTL * getXVal(18) + tlX : 0; y: isTL(18) ? inTop - rTL * getYo(18) + tlY : 0; width: isTL(18) ? rTL * getXVal(18) + tlW : 0; height: isTL(18) ? rTL * getYo(18) + tlH : 0 }
    Region { x: isTL(19) ? inLeft - rTL * getXVal(19) + tlX : 0; y: isTL(19) ? inTop - rTL * getYo(19) + tlY : 0; width: isTL(19) ? rTL * getXVal(19) + tlW : 0; height: isTL(19) ? rTL * getYo(19) + tlH : 0 }
    Region { x: isTL(20) ? inLeft - rTL * getXVal(20) + tlX : 0; y: isTL(20) ? inTop - rTL * getYo(20) + tlY : 0; width: isTL(20) ? rTL * getXVal(20) + tlW : 0; height: isTL(20) ? rTL * getYo(20) + tlH : 0 }
    Region { x: isTL(21) ? inLeft - rTL * getXVal(21) + tlX : 0; y: isTL(21) ? inTop - rTL * getYo(21) + tlY : 0; width: isTL(21) ? rTL * getXVal(21) + tlW : 0; height: isTL(21) ? rTL * getYo(21) + tlH : 0 }
    Region { x: isTL(22) ? inLeft - rTL * getXVal(22) + tlX : 0; y: isTL(22) ? inTop - rTL * getYo(22) + tlY : 0; width: isTL(22) ? rTL * getXVal(22) + tlW : 0; height: isTL(22) ? rTL * getYo(22) + tlH : 0 }
    Region { x: isTL(23) ? inLeft - rTL * getXVal(23) + tlX : 0; y: isTL(23) ? inTop - rTL * getYo(23) + tlY : 0; width: isTL(23) ? rTL * getXVal(23) + tlW : 0; height: isTL(23) ? rTL * getYo(23) + tlH : 0 }
    Region { x: isTL(24) ? inLeft - rTL * getXVal(24) + tlX : 0; y: isTL(24) ? inTop - rTL * getYo(24) + tlY : 0; width: isTL(24) ? rTL * getXVal(24) + tlW : 0; height: isTL(24) ? rTL * getYo(24) + tlH : 0 }
    Region { x: isTL(25) ? inLeft - rTL * getXVal(25) + tlX : 0; y: isTL(25) ? inTop - rTL * getYo(25) + tlY : 0; width: isTL(25) ? rTL * getXVal(25) + tlW : 0; height: isTL(25) ? rTL * getYo(25) + tlH : 0 }
    Region { x: isTL(26) ? inLeft - rTL * getXVal(26) + tlX : 0; y: isTL(26) ? inTop - rTL * getYo(26) + tlY : 0; width: isTL(26) ? rTL * getXVal(26) + tlW : 0; height: isTL(26) ? rTL * getYo(26) + tlH : 0 }
    Region { x: isTL(27) ? inLeft - rTL * getXVal(27) + tlX : 0; y: isTL(27) ? inTop - rTL * getYo(27) + tlY : 0; width: isTL(27) ? rTL * getXVal(27) + tlW : 0; height: isTL(27) ? rTL * getYo(27) + tlH : 0 }
    Region { x: isTL(28) ? inLeft - rTL * getXVal(28) + tlX : 0; y: isTL(28) ? inTop - rTL * getYo(28) + tlY : 0; width: isTL(28) ? rTL * getXVal(28) + tlW : 0; height: isTL(28) ? rTL * getYo(28) + tlH : 0 }
    Region { x: isTL(29) ? inLeft - rTL * getXVal(29) + tlX : 0; y: isTL(29) ? inTop - rTL * getYo(29) + tlY : 0; width: isTL(29) ? rTL * getXVal(29) + tlW : 0; height: isTL(29) ? rTL * getYo(29) + tlH : 0 }
    Region { x: isTL(30) ? inLeft - rTL * getXVal(30) + tlX : 0; y: isTL(30) ? inTop - rTL * getYo(30) + tlY : 0; width: isTL(30) ? rTL * getXVal(30) + tlW : 0; height: isTL(30) ? rTL * getYo(30) + tlH : 0 }
    Region { x: isTL(31) ? inLeft - rTL * getXVal(31) + tlX : 0; y: isTL(31) ? inTop - rTL * getYo(31) + tlY : 0; width: isTL(31) ? rTL * getXVal(31) + tlW : 0; height: isTL(31) ? rTL * getYo(31) + tlH : 0 }
    Region { x: isTL(32) ? inLeft - rTL * getXVal(32) + tlX : 0; y: isTL(32) ? inTop - rTL * getYo(32) + tlY : 0; width: isTL(32) ? rTL * getXVal(32) + tlW : 0; height: isTL(32) ? rTL * getYo(32) + tlH : 0 }
    Region { x: isTL(33) ? inLeft - rTL * getXVal(33) + tlX : 0; y: isTL(33) ? inTop - rTL * getYo(33) + tlY : 0; width: isTL(33) ? rTL * getXVal(33) + tlW : 0; height: isTL(33) ? rTL * getYo(33) + tlH : 0 }
    Region { x: isTL(34) ? inLeft - rTL * getXVal(34) + tlX : 0; y: isTL(34) ? inTop - rTL * getYo(34) + tlY : 0; width: isTL(34) ? rTL * getXVal(34) + tlW : 0; height: isTL(34) ? rTL * getYo(34) + tlH : 0 }
    Region { x: isTL(35) ? inLeft - rTL * getXVal(35) + tlX : 0; y: isTL(35) ? inTop - rTL * getYo(35) + tlY : 0; width: isTL(35) ? rTL * getXVal(35) + tlW : 0; height: isTL(35) ? rTL * getYo(35) + tlH : 0 }
    Region { x: isTL(36) ? inLeft - rTL * getXVal(36) + tlX : 0; y: isTL(36) ? inTop - rTL * getYo(36) + tlY : 0; width: isTL(36) ? rTL * getXVal(36) + tlW : 0; height: isTL(36) ? rTL * getYo(36) + tlH : 0 }
    Region { x: isTL(37) ? inLeft - rTL * getXVal(37) + tlX : 0; y: isTL(37) ? inTop - rTL * getYo(37) + tlY : 0; width: isTL(37) ? rTL * getXVal(37) + tlW : 0; height: isTL(37) ? rTL * getYo(37) + tlH : 0 }
    Region { x: isTL(38) ? inLeft - rTL * getXVal(38) + tlX : 0; y: isTL(38) ? inTop - rTL * getYo(38) + tlY : 0; width: isTL(38) ? rTL * getXVal(38) + tlW : 0; height: isTL(38) ? rTL * getYo(38) + tlH : 0 }
    Region { x: isTL(39) ? inLeft - rTL * getXVal(39) + tlX : 0; y: isTL(39) ? inTop - rTL * getYo(39) + tlY : 0; width: isTL(39) ? rTL * getXVal(39) + tlW : 0; height: isTL(39) ? rTL * getYo(39) + tlH : 0 }
    Region { x: isTL(40) ? inLeft - rTL * getXVal(40) + tlX : 0; y: isTL(40) ? inTop - rTL * getYo(40) + tlY : 0; width: isTL(40) ? rTL * getXVal(40) + tlW : 0; height: isTL(40) ? rTL * getYo(40) + tlH : 0 }
    Region { x: isTL(41) ? inLeft - rTL * getXVal(41) + tlX : 0; y: isTL(41) ? inTop - rTL * getYo(41) + tlY : 0; width: isTL(41) ? rTL * getXVal(41) + tlW : 0; height: isTL(41) ? rTL * getYo(41) + tlH : 0 }
    Region { x: isTL(42) ? inLeft - rTL * getXVal(42) + tlX : 0; y: isTL(42) ? inTop - rTL * getYo(42) + tlY : 0; width: isTL(42) ? rTL * getXVal(42) + tlW : 0; height: isTL(42) ? rTL * getYo(42) + tlH : 0 }
    Region { x: isTL(43) ? inLeft - rTL * getXVal(43) + tlX : 0; y: isTL(43) ? inTop - rTL * getYo(43) + tlY : 0; width: isTL(43) ? rTL * getXVal(43) + tlW : 0; height: isTL(43) ? rTL * getYo(43) + tlH : 0 }
    Region { x: isTL(44) ? inLeft - rTL * getXVal(44) + tlX : 0; y: isTL(44) ? inTop - rTL * getYo(44) + tlY : 0; width: isTL(44) ? rTL * getXVal(44) + tlW : 0; height: isTL(44) ? rTL * getYo(44) + tlH : 0 }
    Region { x: isTL(45) ? inLeft - rTL * getXVal(45) + tlX : 0; y: isTL(45) ? inTop - rTL * getYo(45) + tlY : 0; width: isTL(45) ? rTL * getXVal(45) + tlW : 0; height: isTL(45) ? rTL * getYo(45) + tlH : 0 }
    Region { x: isTL(46) ? inLeft - rTL * getXVal(46) + tlX : 0; y: isTL(46) ? inTop - rTL * getYo(46) + tlY : 0; width: isTL(46) ? rTL * getXVal(46) + tlW : 0; height: isTL(46) ? rTL * getYo(46) + tlH : 0 }
    Region { x: isTL(47) ? inLeft - rTL * getXVal(47) + tlX : 0; y: isTL(47) ? inTop - rTL * getYo(47) + tlY : 0; width: isTL(47) ? rTL * getXVal(47) + tlW : 0; height: isTL(47) ? rTL * getYo(47) + tlH : 0 }
    Region { x: isTL(48) ? inLeft - rTL * getXVal(48) + tlX : 0; y: isTL(48) ? inTop - rTL * getYo(48) + tlY : 0; width: isTL(48) ? rTL * getXVal(48) + tlW : 0; height: isTL(48) ? rTL * getYo(48) + tlH : 0 }
    Region { x: isTL(49) ? inLeft - rTL * getXVal(49) + tlX : 0; y: isTL(49) ? inTop - rTL * getYo(49) + tlY : 0; width: isTL(49) ? rTL * getXVal(49) + tlW : 0; height: isTL(49) ? rTL * getYo(49) + tlH : 0 }
    Region { x: isTL(50) ? inLeft - rTL * getXVal(50) + tlX : 0; y: isTL(50) ? inTop - rTL * getYo(50) + tlY : 0; width: isTL(50) ? rTL * getXVal(50) + tlW : 0; height: isTL(50) ? rTL * getYo(50) + tlH : 0 }
    Region { x: isTL(51) ? inLeft - rTL * getXVal(51) + tlX : 0; y: isTL(51) ? inTop - rTL * getYo(51) + tlY : 0; width: isTL(51) ? rTL * getXVal(51) + tlW : 0; height: isTL(51) ? rTL * getYo(51) + tlH : 0 }
    Region { x: isTL(52) ? inLeft - rTL * getXVal(52) + tlX : 0; y: isTL(52) ? inTop - rTL * getYo(52) + tlY : 0; width: isTL(52) ? rTL * getXVal(52) + tlW : 0; height: isTL(52) ? rTL * getYo(52) + tlH : 0 }
    Region { x: isTL(53) ? inLeft - rTL * getXVal(53) + tlX : 0; y: isTL(53) ? inTop - rTL * getYo(53) + tlY : 0; width: isTL(53) ? rTL * getXVal(53) + tlW : 0; height: isTL(53) ? rTL * getYo(53) + tlH : 0 }
    Region { x: isTL(54) ? inLeft - rTL * getXVal(54) + tlX : 0; y: isTL(54) ? inTop - rTL * getYo(54) + tlY : 0; width: isTL(54) ? rTL * getXVal(54) + tlW : 0; height: isTL(54) ? rTL * getYo(54) + tlH : 0 }
    Region { x: isTL(55) ? inLeft - rTL * getXVal(55) + tlX : 0; y: isTL(55) ? inTop - rTL * getYo(55) + tlY : 0; width: isTL(55) ? rTL * getXVal(55) + tlW : 0; height: isTL(55) ? rTL * getYo(55) + tlH : 0 }
    Region { x: isTL(56) ? inLeft - rTL * getXVal(56) + tlX : 0; y: isTL(56) ? inTop - rTL * getYo(56) + tlY : 0; width: isTL(56) ? rTL * getXVal(56) + tlW : 0; height: isTL(56) ? rTL * getYo(56) + tlH : 0 }
    Region { x: isTL(57) ? inLeft - rTL * getXVal(57) + tlX : 0; y: isTL(57) ? inTop - rTL * getYo(57) + tlY : 0; width: isTL(57) ? rTL * getXVal(57) + tlW : 0; height: isTL(57) ? rTL * getYo(57) + tlH : 0 }
    Region { x: isTL(58) ? inLeft - rTL * getXVal(58) + tlX : 0; y: isTL(58) ? inTop - rTL * getYo(58) + tlY : 0; width: isTL(58) ? rTL * getXVal(58) + tlW : 0; height: isTL(58) ? rTL * getYo(58) + tlH : 0 }
    Region { x: isTL(59) ? inLeft - rTL * getXVal(59) + tlX : 0; y: isTL(59) ? inTop - rTL * getYo(59) + tlY : 0; width: isTL(59) ? rTL * getXVal(59) + tlW : 0; height: isTL(59) ? rTL * getYo(59) + tlH : 0 }
    Region { x: isTL(60) ? inLeft - rTL * getXVal(60) + tlX : 0; y: isTL(60) ? inTop - rTL * getYo(60) + tlY : 0; width: isTL(60) ? rTL * getXVal(60) + tlW : 0; height: isTL(60) ? rTL * getYo(60) + tlH : 0 }
    Region { x: isTL(61) ? inLeft - rTL * getXVal(61) + tlX : 0; y: isTL(61) ? inTop - rTL * getYo(61) + tlY : 0; width: isTL(61) ? rTL * getXVal(61) + tlW : 0; height: isTL(61) ? rTL * getYo(61) + tlH : 0 }
    Region { x: isTL(62) ? inLeft - rTL * getXVal(62) + tlX : 0; y: isTL(62) ? inTop - rTL * getYo(62) + tlY : 0; width: isTL(62) ? rTL * getXVal(62) + tlW : 0; height: isTL(62) ? rTL * getYo(62) + tlH : 0 }
    Region { x: isTL(63) ? inLeft - rTL * getXVal(63) + tlX : 0; y: isTL(63) ? inTop - rTL * getYo(63) + tlY : 0; width: isTL(63) ? rTL * getXVal(63) + tlW : 0; height: isTL(63) ? rTL * getYo(63) + tlH : 0 }
    Region { x: isTL(64) ? inLeft - rTL * getXVal(64) + tlX : 0; y: isTL(64) ? inTop - rTL * getYo(64) + tlY : 0; width: isTL(64) ? rTL * getXVal(64) + tlW : 0; height: isTL(64) ? rTL * getYo(64) + tlH : 0 }
    Region { x: isTL(65) ? inLeft - rTL * getXVal(65) + tlX : 0; y: isTL(65) ? inTop - rTL * getYo(65) + tlY : 0; width: isTL(65) ? rTL * getXVal(65) + tlW : 0; height: isTL(65) ? rTL * getYo(65) + tlH : 0 }
    Region { x: isTL(66) ? inLeft - rTL * getXVal(66) + tlX : 0; y: isTL(66) ? inTop - rTL * getYo(66) + tlY : 0; width: isTL(66) ? rTL * getXVal(66) + tlW : 0; height: isTL(66) ? rTL * getYo(66) + tlH : 0 }
    Region { x: isTL(67) ? inLeft - rTL * getXVal(67) + tlX : 0; y: isTL(67) ? inTop - rTL * getYo(67) + tlY : 0; width: isTL(67) ? rTL * getXVal(67) + tlW : 0; height: isTL(67) ? rTL * getYo(67) + tlH : 0 }
    Region { x: isTL(68) ? inLeft - rTL * getXVal(68) + tlX : 0; y: isTL(68) ? inTop - rTL * getYo(68) + tlY : 0; width: isTL(68) ? rTL * getXVal(68) + tlW : 0; height: isTL(68) ? rTL * getYo(68) + tlH : 0 }
    Region { x: isTL(69) ? inLeft - rTL * getXVal(69) + tlX : 0; y: isTL(69) ? inTop - rTL * getYo(69) + tlY : 0; width: isTL(69) ? rTL * getXVal(69) + tlW : 0; height: isTL(69) ? rTL * getYo(69) + tlH : 0 }
    Region { x: isTL(70) ? inLeft - rTL * getXVal(70) + tlX : 0; y: isTL(70) ? inTop - rTL * getYo(70) + tlY : 0; width: isTL(70) ? rTL * getXVal(70) + tlW : 0; height: isTL(70) ? rTL * getYo(70) + tlH : 0 }
    Region { x: isTL(71) ? inLeft - rTL * getXVal(71) + tlX : 0; y: isTL(71) ? inTop - rTL * getYo(71) + tlY : 0; width: isTL(71) ? rTL * getXVal(71) + tlW : 0; height: isTL(71) ? rTL * getYo(71) + tlH : 0 }
    Region { x: isTL(72) ? inLeft - rTL * getXVal(72) + tlX : 0; y: isTL(72) ? inTop - rTL * getYo(72) + tlY : 0; width: isTL(72) ? rTL * getXVal(72) + tlW : 0; height: isTL(72) ? rTL * getYo(72) + tlH : 0 }
    Region { x: isTL(73) ? inLeft - rTL * getXVal(73) + tlX : 0; y: isTL(73) ? inTop - rTL * getYo(73) + tlY : 0; width: isTL(73) ? rTL * getXVal(73) + tlW : 0; height: isTL(73) ? rTL * getYo(73) + tlH : 0 }
    Region { x: isTL(74) ? inLeft - rTL * getXVal(74) + tlX : 0; y: isTL(74) ? inTop - rTL * getYo(74) + tlY : 0; width: isTL(74) ? rTL * getXVal(74) + tlW : 0; height: isTL(74) ? rTL * getYo(74) + tlH : 0 }
    Region { x: isTL(75) ? inLeft - rTL * getXVal(75) + tlX : 0; y: isTL(75) ? inTop - rTL * getYo(75) + tlY : 0; width: isTL(75) ? rTL * getXVal(75) + tlW : 0; height: isTL(75) ? rTL * getYo(75) + tlH : 0 }
    Region { x: isTL(76) ? inLeft - rTL * getXVal(76) + tlX : 0; y: isTL(76) ? inTop - rTL * getYo(76) + tlY : 0; width: isTL(76) ? rTL * getXVal(76) + tlW : 0; height: isTL(76) ? rTL * getYo(76) + tlH : 0 }
    Region { x: isTL(77) ? inLeft - rTL * getXVal(77) + tlX : 0; y: isTL(77) ? inTop - rTL * getYo(77) + tlY : 0; width: isTL(77) ? rTL * getXVal(77) + tlW : 0; height: isTL(77) ? rTL * getYo(77) + tlH : 0 }
    Region { x: isTL(78) ? inLeft - rTL * getXVal(78) + tlX : 0; y: isTL(78) ? inTop - rTL * getYo(78) + tlY : 0; width: isTL(78) ? rTL * getXVal(78) + tlW : 0; height: isTL(78) ? rTL * getYo(78) + tlH : 0 }
    Region { x: isTL(79) ? inLeft - rTL * getXVal(79) + tlX : 0; y: isTL(79) ? inTop - rTL * getYo(79) + tlY : 0; width: isTL(79) ? rTL * getXVal(79) + tlW : 0; height: isTL(79) ? rTL * getYo(79) + tlH : 0 }
    Region { x: isTL(80) ? inLeft - rTL * getXVal(80) + tlX : 0; y: isTL(80) ? inTop - rTL * getYo(80) + tlY : 0; width: isTL(80) ? rTL * getXVal(80) + tlW : 0; height: isTL(80) ? rTL * getYo(80) + tlH : 0 }
    Region { x: isTL(81) ? inLeft - rTL * getXVal(81) + tlX : 0; y: isTL(81) ? inTop - rTL * getYo(81) + tlY : 0; width: isTL(81) ? rTL * getXVal(81) + tlW : 0; height: isTL(81) ? rTL * getYo(81) + tlH : 0 }
    Region { x: isTL(82) ? inLeft - rTL * getXVal(82) + tlX : 0; y: isTL(82) ? inTop - rTL * getYo(82) + tlY : 0; width: isTL(82) ? rTL * getXVal(82) + tlW : 0; height: isTL(82) ? rTL * getYo(82) + tlH : 0 }
    Region { x: isTL(83) ? inLeft - rTL * getXVal(83) + tlX : 0; y: isTL(83) ? inTop - rTL * getYo(83) + tlY : 0; width: isTL(83) ? rTL * getXVal(83) + tlW : 0; height: isTL(83) ? rTL * getYo(83) + tlH : 0 }
    Region { x: isTL(84) ? inLeft - rTL * getXVal(84) + tlX : 0; y: isTL(84) ? inTop - rTL * getYo(84) + tlY : 0; width: isTL(84) ? rTL * getXVal(84) + tlW : 0; height: isTL(84) ? rTL * getYo(84) + tlH : 0 }
    Region { x: isTL(85) ? inLeft - rTL * getXVal(85) + tlX : 0; y: isTL(85) ? inTop - rTL * getYo(85) + tlY : 0; width: isTL(85) ? rTL * getXVal(85) + tlW : 0; height: isTL(85) ? rTL * getYo(85) + tlH : 0 }
    Region { x: isTL(86) ? inLeft - rTL * getXVal(86) + tlX : 0; y: isTL(86) ? inTop - rTL * getYo(86) + tlY : 0; width: isTL(86) ? rTL * getXVal(86) + tlW : 0; height: isTL(86) ? rTL * getYo(86) + tlH : 0 }
    Region { x: isTL(87) ? inLeft - rTL * getXVal(87) + tlX : 0; y: isTL(87) ? inTop - rTL * getYo(87) + tlY : 0; width: isTL(87) ? rTL * getXVal(87) + tlW : 0; height: isTL(87) ? rTL * getYo(87) + tlH : 0 }
    Region { x: isTL(88) ? inLeft - rTL * getXVal(88) + tlX : 0; y: isTL(88) ? inTop - rTL * getYo(88) + tlY : 0; width: isTL(88) ? rTL * getXVal(88) + tlW : 0; height: isTL(88) ? rTL * getYo(88) + tlH : 0 }
    Region { x: isTL(89) ? inLeft - rTL * getXVal(89) + tlX : 0; y: isTL(89) ? inTop - rTL * getYo(89) + tlY : 0; width: isTL(89) ? rTL * getXVal(89) + tlW : 0; height: isTL(89) ? rTL * getYo(89) + tlH : 0 }
    Region { x: isTL(90) ? inLeft - rTL * getXVal(90) + tlX : 0; y: isTL(90) ? inTop - rTL * getYo(90) + tlY : 0; width: isTL(90) ? rTL * getXVal(90) + tlW : 0; height: isTL(90) ? rTL * getYo(90) + tlH : 0 }
    Region { x: isTL(91) ? inLeft - rTL * getXVal(91) + tlX : 0; y: isTL(91) ? inTop - rTL * getYo(91) + tlY : 0; width: isTL(91) ? rTL * getXVal(91) + tlW : 0; height: isTL(91) ? rTL * getYo(91) + tlH : 0 }
    Region { x: isTL(92) ? inLeft - rTL * getXVal(92) + tlX : 0; y: isTL(92) ? inTop - rTL * getYo(92) + tlY : 0; width: isTL(92) ? rTL * getXVal(92) + tlW : 0; height: isTL(92) ? rTL * getYo(92) + tlH : 0 }
    Region { x: isTL(93) ? inLeft - rTL * getXVal(93) + tlX : 0; y: isTL(93) ? inTop - rTL * getYo(93) + tlY : 0; width: isTL(93) ? rTL * getXVal(93) + tlW : 0; height: isTL(93) ? rTL * getYo(93) + tlH : 0 }
    Region { x: isTL(94) ? inLeft - rTL * getXVal(94) + tlX : 0; y: isTL(94) ? inTop - rTL * getYo(94) + tlY : 0; width: isTL(94) ? rTL * getXVal(94) + tlW : 0; height: isTL(94) ? rTL * getYo(94) + tlH : 0 }
    Region { x: isTL(95) ? inLeft - rTL * getXVal(95) + tlX : 0; y: isTL(95) ? inTop - rTL * getYo(95) + tlY : 0; width: isTL(95) ? rTL * getXVal(95) + tlW : 0; height: isTL(95) ? rTL * getYo(95) + tlH : 0 }
    Region { x: isTL(96) ? inLeft - rTL * getXVal(96) + tlX : 0; y: isTL(96) ? inTop - rTL * getYo(96) + tlY : 0; width: isTL(96) ? rTL * getXVal(96) + tlW : 0; height: isTL(96) ? rTL * getYo(96) + tlH : 0 }
    Region { x: isTL(97) ? inLeft - rTL * getXVal(97) + tlX : 0; y: isTL(97) ? inTop - rTL * getYo(97) + tlY : 0; width: isTL(97) ? rTL * getXVal(97) + tlW : 0; height: isTL(97) ? rTL * getYo(97) + tlH : 0 }
    Region { x: isTL(98) ? inLeft - rTL * getXVal(98) + tlX : 0; y: isTL(98) ? inTop - rTL * getYo(98) + tlY : 0; width: isTL(98) ? rTL * getXVal(98) + tlW : 0; height: isTL(98) ? rTL * getYo(98) + tlH : 0 }
    Region { x: isTL(99) ? inLeft - rTL * getXVal(99) + tlX : 0; y: isTL(99) ? inTop - rTL * getYo(99) + tlY : 0; width: isTL(99) ? rTL * getXVal(99) + tlW : 0; height: isTL(99) ? rTL * getYo(99) + tlH : 0 }
    Region { x: isTL(100) ? inLeft - rTL * getXVal(100) + tlX : 0; y: isTL(100) ? inTop - rTL * getYo(100) + tlY : 0; width: isTL(100) ? rTL * getXVal(100) + tlW : 0; height: isTL(100) ? rTL * getYo(100) + tlH : 0 }

    Region { x: isTR(1) ? inRight + trX : 0; y: isTR(1) ? inTop - rTR * getYo(1) + trY : 0; width: isTR(1) ? rTR * getXVal(1) + trW : 0; height: isTR(1) ? rTR * getYo(1) + trH : 0 }
    Region { x: isTR(2) ? inRight + trX : 0; y: isTR(2) ? inTop - rTR * getYo(2) + trY : 0; width: isTR(2) ? rTR * getXVal(2) + trW : 0; height: isTR(2) ? rTR * getYo(2) + trH : 0 }
    Region { x: isTR(3) ? inRight + trX : 0; y: isTR(3) ? inTop - rTR * getYo(3) + trY : 0; width: isTR(3) ? rTR * getXVal(3) + trW : 0; height: isTR(3) ? rTR * getYo(3) + trH : 0 }
    Region { x: isTR(4) ? inRight + trX : 0; y: isTR(4) ? inTop - rTR * getYo(4) + trY : 0; width: isTR(4) ? rTR * getXVal(4) + trW : 0; height: isTR(4) ? rTR * getYo(4) + trH : 0 }
    Region { x: isTR(5) ? inRight + trX : 0; y: isTR(5) ? inTop - rTR * getYo(5) + trY : 0; width: isTR(5) ? rTR * getXVal(5) + trW : 0; height: isTR(5) ? rTR * getYo(5) + trH : 0 }
    Region { x: isTR(6) ? inRight + trX : 0; y: isTR(6) ? inTop - rTR * getYo(6) + trY : 0; width: isTR(6) ? rTR * getXVal(6) + trW : 0; height: isTR(6) ? rTR * getYo(6) + trH : 0 }
    Region { x: isTR(7) ? inRight + trX : 0; y: isTR(7) ? inTop - rTR * getYo(7) + trY : 0; width: isTR(7) ? rTR * getXVal(7) + trW : 0; height: isTR(7) ? rTR * getYo(7) + trH : 0 }
    Region { x: isTR(8) ? inRight + trX : 0; y: isTR(8) ? inTop - rTR * getYo(8) + trY : 0; width: isTR(8) ? rTR * getXVal(8) + trW : 0; height: isTR(8) ? rTR * getYo(8) + trH : 0 }
    Region { x: isTR(9) ? inRight + trX : 0; y: isTR(9) ? inTop - rTR * getYo(9) + trY : 0; width: isTR(9) ? rTR * getXVal(9) + trW : 0; height: isTR(9) ? rTR * getYo(9) + trH : 0 }
    Region { x: isTR(10) ? inRight + trX : 0; y: isTR(10) ? inTop - rTR * getYo(10) + trY : 0; width: isTR(10) ? rTR * getXVal(10) + trW : 0; height: isTR(10) ? rTR * getYo(10) + trH : 0 }
    Region { x: isTR(11) ? inRight + trX : 0; y: isTR(11) ? inTop - rTR * getYo(11) + trY : 0; width: isTR(11) ? rTR * getXVal(11) + trW : 0; height: isTR(11) ? rTR * getYo(11) + trH : 0 }
    Region { x: isTR(12) ? inRight + trX : 0; y: isTR(12) ? inTop - rTR * getYo(12) + trY : 0; width: isTR(12) ? rTR * getXVal(12) + trW : 0; height: isTR(12) ? rTR * getYo(12) + trH : 0 }
    Region { x: isTR(13) ? inRight + trX : 0; y: isTR(13) ? inTop - rTR * getYo(13) + trY : 0; width: isTR(13) ? rTR * getXVal(13) + trW : 0; height: isTR(13) ? rTR * getYo(13) + trH : 0 }
    Region { x: isTR(14) ? inRight + trX : 0; y: isTR(14) ? inTop - rTR * getYo(14) + trY : 0; width: isTR(14) ? rTR * getXVal(14) + trW : 0; height: isTR(14) ? rTR * getYo(14) + trH : 0 }
    Region { x: isTR(15) ? inRight + trX : 0; y: isTR(15) ? inTop - rTR * getYo(15) + trY : 0; width: isTR(15) ? rTR * getXVal(15) + trW : 0; height: isTR(15) ? rTR * getYo(15) + trH : 0 }
    Region { x: isTR(16) ? inRight + trX : 0; y: isTR(16) ? inTop - rTR * getYo(16) + trY : 0; width: isTR(16) ? rTR * getXVal(16) + trW : 0; height: isTR(16) ? rTR * getYo(16) + trH : 0 }
    Region { x: isTR(17) ? inRight + trX : 0; y: isTR(17) ? inTop - rTR * getYo(17) + trY : 0; width: isTR(17) ? rTR * getXVal(17) + trW : 0; height: isTR(17) ? rTR * getYo(17) + trH : 0 }
    Region { x: isTR(18) ? inRight + trX : 0; y: isTR(18) ? inTop - rTR * getYo(18) + trY : 0; width: isTR(18) ? rTR * getXVal(18) + trW : 0; height: isTR(18) ? rTR * getYo(18) + trH : 0 }
    Region { x: isTR(19) ? inRight + trX : 0; y: isTR(19) ? inTop - rTR * getYo(19) + trY : 0; width: isTR(19) ? rTR * getXVal(19) + trW : 0; height: isTR(19) ? rTR * getYo(19) + trH : 0 }
    Region { x: isTR(20) ? inRight + trX : 0; y: isTR(20) ? inTop - rTR * getYo(20) + trY : 0; width: isTR(20) ? rTR * getXVal(20) + trW : 0; height: isTR(20) ? rTR * getYo(20) + trH : 0 }
    Region { x: isTR(21) ? inRight + trX : 0; y: isTR(21) ? inTop - rTR * getYo(21) + trY : 0; width: isTR(21) ? rTR * getXVal(21) + trW : 0; height: isTR(21) ? rTR * getYo(21) + trH : 0 }
    Region { x: isTR(22) ? inRight + trX : 0; y: isTR(22) ? inTop - rTR * getYo(22) + trY : 0; width: isTR(22) ? rTR * getXVal(22) + trW : 0; height: isTR(22) ? rTR * getYo(22) + trH : 0 }
    Region { x: isTR(23) ? inRight + trX : 0; y: isTR(23) ? inTop - rTR * getYo(23) + trY : 0; width: isTR(23) ? rTR * getXVal(23) + trW : 0; height: isTR(23) ? rTR * getYo(23) + trH : 0 }
    Region { x: isTR(24) ? inRight + trX : 0; y: isTR(24) ? inTop - rTR * getYo(24) + trY : 0; width: isTR(24) ? rTR * getXVal(24) + trW : 0; height: isTR(24) ? rTR * getYo(24) + trH : 0 }
    Region { x: isTR(25) ? inRight + trX : 0; y: isTR(25) ? inTop - rTR * getYo(25) + trY : 0; width: isTR(25) ? rTR * getXVal(25) + trW : 0; height: isTR(25) ? rTR * getYo(25) + trH : 0 }
    Region { x: isTR(26) ? inRight + trX : 0; y: isTR(26) ? inTop - rTR * getYo(26) + trY : 0; width: isTR(26) ? rTR * getXVal(26) + trW : 0; height: isTR(26) ? rTR * getYo(26) + trH : 0 }
    Region { x: isTR(27) ? inRight + trX : 0; y: isTR(27) ? inTop - rTR * getYo(27) + trY : 0; width: isTR(27) ? rTR * getXVal(27) + trW : 0; height: isTR(27) ? rTR * getYo(27) + trH : 0 }
    Region { x: isTR(28) ? inRight + trX : 0; y: isTR(28) ? inTop - rTR * getYo(28) + trY : 0; width: isTR(28) ? rTR * getXVal(28) + trW : 0; height: isTR(28) ? rTR * getYo(28) + trH : 0 }
    Region { x: isTR(29) ? inRight + trX : 0; y: isTR(29) ? inTop - rTR * getYo(29) + trY : 0; width: isTR(29) ? rTR * getXVal(29) + trW : 0; height: isTR(29) ? rTR * getYo(29) + trH : 0 }
    Region { x: isTR(30) ? inRight + trX : 0; y: isTR(30) ? inTop - rTR * getYo(30) + trY : 0; width: isTR(30) ? rTR * getXVal(30) + trW : 0; height: isTR(30) ? rTR * getYo(30) + trH : 0 }
    Region { x: isTR(31) ? inRight + trX : 0; y: isTR(31) ? inTop - rTR * getYo(31) + trY : 0; width: isTR(31) ? rTR * getXVal(31) + trW : 0; height: isTR(31) ? rTR * getYo(31) + trH : 0 }
    Region { x: isTR(32) ? inRight + trX : 0; y: isTR(32) ? inTop - rTR * getYo(32) + trY : 0; width: isTR(32) ? rTR * getXVal(32) + trW : 0; height: isTR(32) ? rTR * getYo(32) + trH : 0 }
    Region { x: isTR(33) ? inRight + trX : 0; y: isTR(33) ? inTop - rTR * getYo(33) + trY : 0; width: isTR(33) ? rTR * getXVal(33) + trW : 0; height: isTR(33) ? rTR * getYo(33) + trH : 0 }
    Region { x: isTR(34) ? inRight + trX : 0; y: isTR(34) ? inTop - rTR * getYo(34) + trY : 0; width: isTR(34) ? rTR * getXVal(34) + trW : 0; height: isTR(34) ? rTR * getYo(34) + trH : 0 }
    Region { x: isTR(35) ? inRight + trX : 0; y: isTR(35) ? inTop - rTR * getYo(35) + trY : 0; width: isTR(35) ? rTR * getXVal(35) + trW : 0; height: isTR(35) ? rTR * getYo(35) + trH : 0 }
    Region { x: isTR(36) ? inRight + trX : 0; y: isTR(36) ? inTop - rTR * getYo(36) + trY : 0; width: isTR(36) ? rTR * getXVal(36) + trW : 0; height: isTR(36) ? rTR * getYo(36) + trH : 0 }
    Region { x: isTR(37) ? inRight + trX : 0; y: isTR(37) ? inTop - rTR * getYo(37) + trY : 0; width: isTR(37) ? rTR * getXVal(37) + trW : 0; height: isTR(37) ? rTR * getYo(37) + trH : 0 }
    Region { x: isTR(38) ? inRight + trX : 0; y: isTR(38) ? inTop - rTR * getYo(38) + trY : 0; width: isTR(38) ? rTR * getXVal(38) + trW : 0; height: isTR(38) ? rTR * getYo(38) + trH : 0 }
    Region { x: isTR(39) ? inRight + trX : 0; y: isTR(39) ? inTop - rTR * getYo(39) + trY : 0; width: isTR(39) ? rTR * getXVal(39) + trW : 0; height: isTR(39) ? rTR * getYo(39) + trH : 0 }
    Region { x: isTR(40) ? inRight + trX : 0; y: isTR(40) ? inTop - rTR * getYo(40) + trY : 0; width: isTR(40) ? rTR * getXVal(40) + trW : 0; height: isTR(40) ? rTR * getYo(40) + trH : 0 }
    Region { x: isTR(41) ? inRight + trX : 0; y: isTR(41) ? inTop - rTR * getYo(41) + trY : 0; width: isTR(41) ? rTR * getXVal(41) + trW : 0; height: isTR(41) ? rTR * getYo(41) + trH : 0 }
    Region { x: isTR(42) ? inRight + trX : 0; y: isTR(42) ? inTop - rTR * getYo(42) + trY : 0; width: isTR(42) ? rTR * getXVal(42) + trW : 0; height: isTR(42) ? rTR * getYo(42) + trH : 0 }
    Region { x: isTR(43) ? inRight + trX : 0; y: isTR(43) ? inTop - rTR * getYo(43) + trY : 0; width: isTR(43) ? rTR * getXVal(43) + trW : 0; height: isTR(43) ? rTR * getYo(43) + trH : 0 }
    Region { x: isTR(44) ? inRight + trX : 0; y: isTR(44) ? inTop - rTR * getYo(44) + trY : 0; width: isTR(44) ? rTR * getXVal(44) + trW : 0; height: isTR(44) ? rTR * getYo(44) + trH : 0 }
    Region { x: isTR(45) ? inRight + trX : 0; y: isTR(45) ? inTop - rTR * getYo(45) + trY : 0; width: isTR(45) ? rTR * getXVal(45) + trW : 0; height: isTR(45) ? rTR * getYo(45) + trH : 0 }
    Region { x: isTR(46) ? inRight + trX : 0; y: isTR(46) ? inTop - rTR * getYo(46) + trY : 0; width: isTR(46) ? rTR * getXVal(46) + trW : 0; height: isTR(46) ? rTR * getYo(46) + trH : 0 }
    Region { x: isTR(47) ? inRight + trX : 0; y: isTR(47) ? inTop - rTR * getYo(47) + trY : 0; width: isTR(47) ? rTR * getXVal(47) + trW : 0; height: isTR(47) ? rTR * getYo(47) + trH : 0 }
    Region { x: isTR(48) ? inRight + trX : 0; y: isTR(48) ? inTop - rTR * getYo(48) + trY : 0; width: isTR(48) ? rTR * getXVal(48) + trW : 0; height: isTR(48) ? rTR * getYo(48) + trH : 0 }
    Region { x: isTR(49) ? inRight + trX : 0; y: isTR(49) ? inTop - rTR * getYo(49) + trY : 0; width: isTR(49) ? rTR * getXVal(49) + trW : 0; height: isTR(49) ? rTR * getYo(49) + trH : 0 }
    Region { x: isTR(50) ? inRight + trX : 0; y: isTR(50) ? inTop - rTR * getYo(50) + trY : 0; width: isTR(50) ? rTR * getXVal(50) + trW : 0; height: isTR(50) ? rTR * getYo(50) + trH : 0 }
    Region { x: isTR(51) ? inRight + trX : 0; y: isTR(51) ? inTop - rTR * getYo(51) + trY : 0; width: isTR(51) ? rTR * getXVal(51) + trW : 0; height: isTR(51) ? rTR * getYo(51) + trH : 0 }
    Region { x: isTR(52) ? inRight + trX : 0; y: isTR(52) ? inTop - rTR * getYo(52) + trY : 0; width: isTR(52) ? rTR * getXVal(52) + trW : 0; height: isTR(52) ? rTR * getYo(52) + trH : 0 }
    Region { x: isTR(53) ? inRight + trX : 0; y: isTR(53) ? inTop - rTR * getYo(53) + trY : 0; width: isTR(53) ? rTR * getXVal(53) + trW : 0; height: isTR(53) ? rTR * getYo(53) + trH : 0 }
    Region { x: isTR(54) ? inRight + trX : 0; y: isTR(54) ? inTop - rTR * getYo(54) + trY : 0; width: isTR(54) ? rTR * getXVal(54) + trW : 0; height: isTR(54) ? rTR * getYo(54) + trH : 0 }
    Region { x: isTR(55) ? inRight + trX : 0; y: isTR(55) ? inTop - rTR * getYo(55) + trY : 0; width: isTR(55) ? rTR * getXVal(55) + trW : 0; height: isTR(55) ? rTR * getYo(55) + trH : 0 }
    Region { x: isTR(56) ? inRight + trX : 0; y: isTR(56) ? inTop - rTR * getYo(56) + trY : 0; width: isTR(56) ? rTR * getXVal(56) + trW : 0; height: isTR(56) ? rTR * getYo(56) + trH : 0 }
    Region { x: isTR(57) ? inRight + trX : 0; y: isTR(57) ? inTop - rTR * getYo(57) + trY : 0; width: isTR(57) ? rTR * getXVal(57) + trW : 0; height: isTR(57) ? rTR * getYo(57) + trH : 0 }
    Region { x: isTR(58) ? inRight + trX : 0; y: isTR(58) ? inTop - rTR * getYo(58) + trY : 0; width: isTR(58) ? rTR * getXVal(58) + trW : 0; height: isTR(58) ? rTR * getYo(58) + trH : 0 }
    Region { x: isTR(59) ? inRight + trX : 0; y: isTR(59) ? inTop - rTR * getYo(59) + trY : 0; width: isTR(59) ? rTR * getXVal(59) + trW : 0; height: isTR(59) ? rTR * getYo(59) + trH : 0 }
    Region { x: isTR(60) ? inRight + trX : 0; y: isTR(60) ? inTop - rTR * getYo(60) + trY : 0; width: isTR(60) ? rTR * getXVal(60) + trW : 0; height: isTR(60) ? rTR * getYo(60) + trH : 0 }
    Region { x: isTR(61) ? inRight + trX : 0; y: isTR(61) ? inTop - rTR * getYo(61) + trY : 0; width: isTR(61) ? rTR * getXVal(61) + trW : 0; height: isTR(61) ? rTR * getYo(61) + trH : 0 }
    Region { x: isTR(62) ? inRight + trX : 0; y: isTR(62) ? inTop - rTR * getYo(62) + trY : 0; width: isTR(62) ? rTR * getXVal(62) + trW : 0; height: isTR(62) ? rTR * getYo(62) + trH : 0 }
    Region { x: isTR(63) ? inRight + trX : 0; y: isTR(63) ? inTop - rTR * getYo(63) + trY : 0; width: isTR(63) ? rTR * getXVal(63) + trW : 0; height: isTR(63) ? rTR * getYo(63) + trH : 0 }
    Region { x: isTR(64) ? inRight + trX : 0; y: isTR(64) ? inTop - rTR * getYo(64) + trY : 0; width: isTR(64) ? rTR * getXVal(64) + trW : 0; height: isTR(64) ? rTR * getYo(64) + trH : 0 }
    Region { x: isTR(65) ? inRight + trX : 0; y: isTR(65) ? inTop - rTR * getYo(65) + trY : 0; width: isTR(65) ? rTR * getXVal(65) + trW : 0; height: isTR(65) ? rTR * getYo(65) + trH : 0 }
    Region { x: isTR(66) ? inRight + trX : 0; y: isTR(66) ? inTop - rTR * getYo(66) + trY : 0; width: isTR(66) ? rTR * getXVal(66) + trW : 0; height: isTR(66) ? rTR * getYo(66) + trH : 0 }
    Region { x: isTR(67) ? inRight + trX : 0; y: isTR(67) ? inTop - rTR * getYo(67) + trY : 0; width: isTR(67) ? rTR * getXVal(67) + trW : 0; height: isTR(67) ? rTR * getYo(67) + trH : 0 }
    Region { x: isTR(68) ? inRight + trX : 0; y: isTR(68) ? inTop - rTR * getYo(68) + trY : 0; width: isTR(68) ? rTR * getXVal(68) + trW : 0; height: isTR(68) ? rTR * getYo(68) + trH : 0 }
    Region { x: isTR(69) ? inRight + trX : 0; y: isTR(69) ? inTop - rTR * getYo(69) + trY : 0; width: isTR(69) ? rTR * getXVal(69) + trW : 0; height: isTR(69) ? rTR * getYo(69) + trH : 0 }
    Region { x: isTR(70) ? inRight + trX : 0; y: isTR(70) ? inTop - rTR * getYo(70) + trY : 0; width: isTR(70) ? rTR * getXVal(70) + trW : 0; height: isTR(70) ? rTR * getYo(70) + trH : 0 }
    Region { x: isTR(71) ? inRight + trX : 0; y: isTR(71) ? inTop - rTR * getYo(71) + trY : 0; width: isTR(71) ? rTR * getXVal(71) + trW : 0; height: isTR(71) ? rTR * getYo(71) + trH : 0 }
    Region { x: isTR(72) ? inRight + trX : 0; y: isTR(72) ? inTop - rTR * getYo(72) + trY : 0; width: isTR(72) ? rTR * getXVal(72) + trW : 0; height: isTR(72) ? rTR * getYo(72) + trH : 0 }
    Region { x: isTR(73) ? inRight + trX : 0; y: isTR(73) ? inTop - rTR * getYo(73) + trY : 0; width: isTR(73) ? rTR * getXVal(73) + trW : 0; height: isTR(73) ? rTR * getYo(73) + trH : 0 }
    Region { x: isTR(74) ? inRight + trX : 0; y: isTR(74) ? inTop - rTR * getYo(74) + trY : 0; width: isTR(74) ? rTR * getXVal(74) + trW : 0; height: isTR(74) ? rTR * getYo(74) + trH : 0 }
    Region { x: isTR(75) ? inRight + trX : 0; y: isTR(75) ? inTop - rTR * getYo(75) + trY : 0; width: isTR(75) ? rTR * getXVal(75) + trW : 0; height: isTR(75) ? rTR * getYo(75) + trH : 0 }
    Region { x: isTR(76) ? inRight + trX : 0; y: isTR(76) ? inTop - rTR * getYo(76) + trY : 0; width: isTR(76) ? rTR * getXVal(76) + trW : 0; height: isTR(76) ? rTR * getYo(76) + trH : 0 }
    Region { x: isTR(77) ? inRight + trX : 0; y: isTR(77) ? inTop - rTR * getYo(77) + trY : 0; width: isTR(77) ? rTR * getXVal(77) + trW : 0; height: isTR(77) ? rTR * getYo(77) + trH : 0 }
    Region { x: isTR(78) ? inRight + trX : 0; y: isTR(78) ? inTop - rTR * getYo(78) + trY : 0; width: isTR(78) ? rTR * getXVal(78) + trW : 0; height: isTR(78) ? rTR * getYo(78) + trH : 0 }
    Region { x: isTR(79) ? inRight + trX : 0; y: isTR(79) ? inTop - rTR * getYo(79) + trY : 0; width: isTR(79) ? rTR * getXVal(79) + trW : 0; height: isTR(79) ? rTR * getYo(79) + trH : 0 }
    Region { x: isTR(80) ? inRight + trX : 0; y: isTR(80) ? inTop - rTR * getYo(80) + trY : 0; width: isTR(80) ? rTR * getXVal(80) + trW : 0; height: isTR(80) ? rTR * getYo(80) + trH : 0 }
    Region { x: isTR(81) ? inRight + trX : 0; y: isTR(81) ? inTop - rTR * getYo(81) + trY : 0; width: isTR(81) ? rTR * getXVal(81) + trW : 0; height: isTR(81) ? rTR * getYo(81) + trH : 0 }
    Region { x: isTR(82) ? inRight + trX : 0; y: isTR(82) ? inTop - rTR * getYo(82) + trY : 0; width: isTR(82) ? rTR * getXVal(82) + trW : 0; height: isTR(82) ? rTR * getYo(82) + trH : 0 }
    Region { x: isTR(83) ? inRight + trX : 0; y: isTR(83) ? inTop - rTR * getYo(83) + trY : 0; width: isTR(83) ? rTR * getXVal(83) + trW : 0; height: isTR(83) ? rTR * getYo(83) + trH : 0 }
    Region { x: isTR(84) ? inRight + trX : 0; y: isTR(84) ? inTop - rTR * getYo(84) + trY : 0; width: isTR(84) ? rTR * getXVal(84) + trW : 0; height: isTR(84) ? rTR * getYo(84) + trH : 0 }
    Region { x: isTR(85) ? inRight + trX : 0; y: isTR(85) ? inTop - rTR * getYo(85) + trY : 0; width: isTR(85) ? rTR * getXVal(85) + trW : 0; height: isTR(85) ? rTR * getYo(85) + trH : 0 }
    Region { x: isTR(86) ? inRight + trX : 0; y: isTR(86) ? inTop - rTR * getYo(86) + trY : 0; width: isTR(86) ? rTR * getXVal(86) + trW : 0; height: isTR(86) ? rTR * getYo(86) + trH : 0 }
    Region { x: isTR(87) ? inRight + trX : 0; y: isTR(87) ? inTop - rTR * getYo(87) + trY : 0; width: isTR(87) ? rTR * getXVal(87) + trW : 0; height: isTR(87) ? rTR * getYo(87) + trH : 0 }
    Region { x: isTR(88) ? inRight + trX : 0; y: isTR(88) ? inTop - rTR * getYo(88) + trY : 0; width: isTR(88) ? rTR * getXVal(88) + trW : 0; height: isTR(88) ? rTR * getYo(88) + trH : 0 }
    Region { x: isTR(89) ? inRight + trX : 0; y: isTR(89) ? inTop - rTR * getYo(89) + trY : 0; width: isTR(89) ? rTR * getXVal(89) + trW : 0; height: isTR(89) ? rTR * getYo(89) + trH : 0 }
    Region { x: isTR(90) ? inRight + trX : 0; y: isTR(90) ? inTop - rTR * getYo(90) + trY : 0; width: isTR(90) ? rTR * getXVal(90) + trW : 0; height: isTR(90) ? rTR * getYo(90) + trH : 0 }
    Region { x: isTR(91) ? inRight + trX : 0; y: isTR(91) ? inTop - rTR * getYo(91) + trY : 0; width: isTR(91) ? rTR * getXVal(91) + trW : 0; height: isTR(91) ? rTR * getYo(91) + trH : 0 }
    Region { x: isTR(92) ? inRight + trX : 0; y: isTR(92) ? inTop - rTR * getYo(92) + trY : 0; width: isTR(92) ? rTR * getXVal(92) + trW : 0; height: isTR(92) ? rTR * getYo(92) + trH : 0 }
    Region { x: isTR(93) ? inRight + trX : 0; y: isTR(93) ? inTop - rTR * getYo(93) + trY : 0; width: isTR(93) ? rTR * getXVal(93) + trW : 0; height: isTR(93) ? rTR * getYo(93) + trH : 0 }
    Region { x: isTR(94) ? inRight + trX : 0; y: isTR(94) ? inTop - rTR * getYo(94) + trY : 0; width: isTR(94) ? rTR * getXVal(94) + trW : 0; height: isTR(94) ? rTR * getYo(94) + trH : 0 }
    Region { x: isTR(95) ? inRight + trX : 0; y: isTR(95) ? inTop - rTR * getYo(95) + trY : 0; width: isTR(95) ? rTR * getXVal(95) + trW : 0; height: isTR(95) ? rTR * getYo(95) + trH : 0 }
    Region { x: isTR(96) ? inRight + trX : 0; y: isTR(96) ? inTop - rTR * getYo(96) + trY : 0; width: isTR(96) ? rTR * getXVal(96) + trW : 0; height: isTR(96) ? rTR * getYo(96) + trH : 0 }
    Region { x: isTR(97) ? inRight + trX : 0; y: isTR(97) ? inTop - rTR * getYo(97) + trY : 0; width: isTR(97) ? rTR * getXVal(97) + trW : 0; height: isTR(97) ? rTR * getYo(97) + trH : 0 }
    Region { x: isTR(98) ? inRight + trX : 0; y: isTR(98) ? inTop - rTR * getYo(98) + trY : 0; width: isTR(98) ? rTR * getXVal(98) + trW : 0; height: isTR(98) ? rTR * getYo(98) + trH : 0 }
    Region { x: isTR(99) ? inRight + trX : 0; y: isTR(99) ? inTop - rTR * getYo(99) + trY : 0; width: isTR(99) ? rTR * getXVal(99) + trW : 0; height: isTR(99) ? rTR * getYo(99) + trH : 0 }
    Region { x: isTR(100) ? inRight + trX : 0; y: isTR(100) ? inTop - rTR * getYo(100) + trY : 0; width: isTR(100) ? rTR * getXVal(100) + trW : 0; height: isTR(100) ? rTR * getYo(100) + trH : 0 }

    Region { x: isBL(1) ? inLeft - rBL * getXVal(1) + 1 + blX : 0; y: isBL(1) ? inBottom + blY : 0; width: isBL(1) ? rBL * getXVal(1) + blW : 0; height: isBL(1) ? rBL * getYo(1) + blH : 0 }
    Region { x: isBL(2) ? inLeft - rBL * getXVal(2) + 1 + blX : 0; y: isBL(2) ? inBottom + blY : 0; width: isBL(2) ? rBL * getXVal(2) + blW : 0; height: isBL(2) ? rBL * getYo(2) + blH : 0 }
    Region { x: isBL(3) ? inLeft - rBL * getXVal(3) + 1 + blX : 0; y: isBL(3) ? inBottom + blY : 0; width: isBL(3) ? rBL * getXVal(3) + blW : 0; height: isBL(3) ? rBL * getYo(3) + blH : 0 }
    Region { x: isBL(4) ? inLeft - rBL * getXVal(4) + 1 + blX : 0; y: isBL(4) ? inBottom + blY : 0; width: isBL(4) ? rBL * getXVal(4) + blW : 0; height: isBL(4) ? rBL * getYo(4) + blH : 0 }
    Region { x: isBL(5) ? inLeft - rBL * getXVal(5) + 1 + blX : 0; y: isBL(5) ? inBottom + blY : 0; width: isBL(5) ? rBL * getXVal(5) + blW : 0; height: isBL(5) ? rBL * getYo(5) + blH : 0 }
    Region { x: isBL(6) ? inLeft - rBL * getXVal(6) + 1 + blX : 0; y: isBL(6) ? inBottom + blY : 0; width: isBL(6) ? rBL * getXVal(6) + blW : 0; height: isBL(6) ? rBL * getYo(6) + blH : 0 }
    Region { x: isBL(7) ? inLeft - rBL * getXVal(7) + 1 + blX : 0; y: isBL(7) ? inBottom + blY : 0; width: isBL(7) ? rBL * getXVal(7) + blW : 0; height: isBL(7) ? rBL * getYo(7) + blH : 0 }
    Region { x: isBL(8) ? inLeft - rBL * getXVal(8) + 1 + blX : 0; y: isBL(8) ? inBottom + blY : 0; width: isBL(8) ? rBL * getXVal(8) + blW : 0; height: isBL(8) ? rBL * getYo(8) + blH : 0 }
    Region { x: isBL(9) ? inLeft - rBL * getXVal(9) + 1 + blX : 0; y: isBL(9) ? inBottom + blY : 0; width: isBL(9) ? rBL * getXVal(9) + blW : 0; height: isBL(9) ? rBL * getYo(9) + blH : 0 }
    Region { x: isBL(10) ? inLeft - rBL * getXVal(10) + 1 + blX : 0; y: isBL(10) ? inBottom + blY : 0; width: isBL(10) ? rBL * getXVal(10) + blW : 0; height: isBL(10) ? rBL * getYo(10) + blH : 0 }
    Region { x: isBL(11) ? inLeft - rBL * getXVal(11) + 1 + blX : 0; y: isBL(11) ? inBottom + blY : 0; width: isBL(11) ? rBL * getXVal(11) + blW : 0; height: isBL(11) ? rBL * getYo(11) + blH : 0 }
    Region { x: isBL(12) ? inLeft - rBL * getXVal(12) + 1 + blX : 0; y: isBL(12) ? inBottom + blY : 0; width: isBL(12) ? rBL * getXVal(12) + blW : 0; height: isBL(12) ? rBL * getYo(12) + blH : 0 }
    Region { x: isBL(13) ? inLeft - rBL * getXVal(13) + 1 + blX : 0; y: isBL(13) ? inBottom + blY : 0; width: isBL(13) ? rBL * getXVal(13) + blW : 0; height: isBL(13) ? rBL * getYo(13) + blH : 0 }
    Region { x: isBL(14) ? inLeft - rBL * getXVal(14) + 1 + blX : 0; y: isBL(14) ? inBottom + blY : 0; width: isBL(14) ? rBL * getXVal(14) + blW : 0; height: isBL(14) ? rBL * getYo(14) + blH : 0 }
    Region { x: isBL(15) ? inLeft - rBL * getXVal(15) + 1 + blX : 0; y: isBL(15) ? inBottom + blY : 0; width: isBL(15) ? rBL * getXVal(15) + blW : 0; height: isBL(15) ? rBL * getYo(15) + blH : 0 }
    Region { x: isBL(16) ? inLeft - rBL * getXVal(16) + 1 + blX : 0; y: isBL(16) ? inBottom + blY : 0; width: isBL(16) ? rBL * getXVal(16) + blW : 0; height: isBL(16) ? rBL * getYo(16) + blH : 0 }
    Region { x: isBL(17) ? inLeft - rBL * getXVal(17) + 1 + blX : 0; y: isBL(17) ? inBottom + blY : 0; width: isBL(17) ? rBL * getXVal(17) + blW : 0; height: isBL(17) ? rBL * getYo(17) + blH : 0 }
    Region { x: isBL(18) ? inLeft - rBL * getXVal(18) + 1 + blX : 0; y: isBL(18) ? inBottom + blY : 0; width: isBL(18) ? rBL * getXVal(18) + blW : 0; height: isBL(18) ? rBL * getYo(18) + blH : 0 }
    Region { x: isBL(19) ? inLeft - rBL * getXVal(19) + 1 + blX : 0; y: isBL(19) ? inBottom + blY : 0; width: isBL(19) ? rBL * getXVal(19) + blW : 0; height: isBL(19) ? rBL * getYo(19) + blH : 0 }
    Region { x: isBL(20) ? inLeft - rBL * getXVal(20) + 1 + blX : 0; y: isBL(20) ? inBottom + blY : 0; width: isBL(20) ? rBL * getXVal(20) + blW : 0; height: isBL(20) ? rBL * getYo(20) + blH : 0 }
    Region { x: isBL(21) ? inLeft - rBL * getXVal(21) + 1 + blX : 0; y: isBL(21) ? inBottom + blY : 0; width: isBL(21) ? rBL * getXVal(21) + blW : 0; height: isBL(21) ? rBL * getYo(21) + blH : 0 }
    Region { x: isBL(22) ? inLeft - rBL * getXVal(22) + 1 + blX : 0; y: isBL(22) ? inBottom + blY : 0; width: isBL(22) ? rBL * getXVal(22) + blW : 0; height: isBL(22) ? rBL * getYo(22) + blH : 0 }
    Region { x: isBL(23) ? inLeft - rBL * getXVal(23) + 1 + blX : 0; y: isBL(23) ? inBottom + blY : 0; width: isBL(23) ? rBL * getXVal(23) + blW : 0; height: isBL(23) ? rBL * getYo(23) + blH : 0 }
    Region { x: isBL(24) ? inLeft - rBL * getXVal(24) + 1 + blX : 0; y: isBL(24) ? inBottom + blY : 0; width: isBL(24) ? rBL * getXVal(24) + blW : 0; height: isBL(24) ? rBL * getYo(24) + blH : 0 }
    Region { x: isBL(25) ? inLeft - rBL * getXVal(25) + 1 + blX : 0; y: isBL(25) ? inBottom + blY : 0; width: isBL(25) ? rBL * getXVal(25) + blW : 0; height: isBL(25) ? rBL * getYo(25) + blH : 0 }
    Region { x: isBL(26) ? inLeft - rBL * getXVal(26) + 1 + blX : 0; y: isBL(26) ? inBottom + blY : 0; width: isBL(26) ? rBL * getXVal(26) + blW : 0; height: isBL(26) ? rBL * getYo(26) + blH : 0 }
    Region { x: isBL(27) ? inLeft - rBL * getXVal(27) + 1 + blX : 0; y: isBL(27) ? inBottom + blY : 0; width: isBL(27) ? rBL * getXVal(27) + blW : 0; height: isBL(27) ? rBL * getYo(27) + blH : 0 }
    Region { x: isBL(28) ? inLeft - rBL * getXVal(28) + 1 + blX : 0; y: isBL(28) ? inBottom + blY : 0; width: isBL(28) ? rBL * getXVal(28) + blW : 0; height: isBL(28) ? rBL * getYo(28) + blH : 0 }
    Region { x: isBL(29) ? inLeft - rBL * getXVal(29) + 1 + blX : 0; y: isBL(29) ? inBottom + blY : 0; width: isBL(29) ? rBL * getXVal(29) + blW : 0; height: isBL(29) ? rBL * getYo(29) + blH : 0 }
    Region { x: isBL(30) ? inLeft - rBL * getXVal(30) + 1 + blX : 0; y: isBL(30) ? inBottom + blY : 0; width: isBL(30) ? rBL * getXVal(30) + blW : 0; height: isBL(30) ? rBL * getYo(30) + blH : 0 }
    Region { x: isBL(31) ? inLeft - rBL * getXVal(31) + 1 + blX : 0; y: isBL(31) ? inBottom + blY : 0; width: isBL(31) ? rBL * getXVal(31) + blW : 0; height: isBL(31) ? rBL * getYo(31) + blH : 0 }
    Region { x: isBL(32) ? inLeft - rBL * getXVal(32) + 1 + blX : 0; y: isBL(32) ? inBottom + blY : 0; width: isBL(32) ? rBL * getXVal(32) + blW : 0; height: isBL(32) ? rBL * getYo(32) + blH : 0 }
    Region { x: isBL(33) ? inLeft - rBL * getXVal(33) + 1 + blX : 0; y: isBL(33) ? inBottom + blY : 0; width: isBL(33) ? rBL * getXVal(33) + blW : 0; height: isBL(33) ? rBL * getYo(33) + blH : 0 }
    Region { x: isBL(34) ? inLeft - rBL * getXVal(34) + 1 + blX : 0; y: isBL(34) ? inBottom + blY : 0; width: isBL(34) ? rBL * getXVal(34) + blW : 0; height: isBL(34) ? rBL * getYo(34) + blH : 0 }
    Region { x: isBL(35) ? inLeft - rBL * getXVal(35) + 1 + blX : 0; y: isBL(35) ? inBottom + blY : 0; width: isBL(35) ? rBL * getXVal(35) + blW : 0; height: isBL(35) ? rBL * getYo(35) + blH : 0 }
    Region { x: isBL(36) ? inLeft - rBL * getXVal(36) + 1 + blX : 0; y: isBL(36) ? inBottom + blY : 0; width: isBL(36) ? rBL * getXVal(36) + blW : 0; height: isBL(36) ? rBL * getYo(36) + blH : 0 }
    Region { x: isBL(37) ? inLeft - rBL * getXVal(37) + 1 + blX : 0; y: isBL(37) ? inBottom + blY : 0; width: isBL(37) ? rBL * getXVal(37) + blW : 0; height: isBL(37) ? rBL * getYo(37) + blH : 0 }
    Region { x: isBL(38) ? inLeft - rBL * getXVal(38) + 1 + blX : 0; y: isBL(38) ? inBottom + blY : 0; width: isBL(38) ? rBL * getXVal(38) + blW : 0; height: isBL(38) ? rBL * getYo(38) + blH : 0 }
    Region { x: isBL(39) ? inLeft - rBL * getXVal(39) + 1 + blX : 0; y: isBL(39) ? inBottom + blY : 0; width: isBL(39) ? rBL * getXVal(39) + blW : 0; height: isBL(39) ? rBL * getYo(39) + blH : 0 }
    Region { x: isBL(40) ? inLeft - rBL * getXVal(40) + 1 + blX : 0; y: isBL(40) ? inBottom + blY : 0; width: isBL(40) ? rBL * getXVal(40) + blW : 0; height: isBL(40) ? rBL * getYo(40) + blH : 0 }
    Region { x: isBL(41) ? inLeft - rBL * getXVal(41) + 1 + blX : 0; y: isBL(41) ? inBottom + blY : 0; width: isBL(41) ? rBL * getXVal(41) + blW : 0; height: isBL(41) ? rBL * getYo(41) + blH : 0 }
    Region { x: isBL(42) ? inLeft - rBL * getXVal(42) + 1 + blX : 0; y: isBL(42) ? inBottom + blY : 0; width: isBL(42) ? rBL * getXVal(42) + blW : 0; height: isBL(42) ? rBL * getYo(42) + blH : 0 }
    Region { x: isBL(43) ? inLeft - rBL * getXVal(43) + 1 + blX : 0; y: isBL(43) ? inBottom + blY : 0; width: isBL(43) ? rBL * getXVal(43) + blW : 0; height: isBL(43) ? rBL * getYo(43) + blH : 0 }
    Region { x: isBL(44) ? inLeft - rBL * getXVal(44) + 1 + blX : 0; y: isBL(44) ? inBottom + blY : 0; width: isBL(44) ? rBL * getXVal(44) + blW : 0; height: isBL(44) ? rBL * getYo(44) + blH : 0 }
    Region { x: isBL(45) ? inLeft - rBL * getXVal(45) + 1 + blX : 0; y: isBL(45) ? inBottom + blY : 0; width: isBL(45) ? rBL * getXVal(45) + blW : 0; height: isBL(45) ? rBL * getYo(45) + blH : 0 }
    Region { x: isBL(46) ? inLeft - rBL * getXVal(46) + 1 + blX : 0; y: isBL(46) ? inBottom + blY : 0; width: isBL(46) ? rBL * getXVal(46) + blW : 0; height: isBL(46) ? rBL * getYo(46) + blH : 0 }
    Region { x: isBL(47) ? inLeft - rBL * getXVal(47) + 1 + blX : 0; y: isBL(47) ? inBottom + blY : 0; width: isBL(47) ? rBL * getXVal(47) + blW : 0; height: isBL(47) ? rBL * getYo(47) + blH : 0 }
    Region { x: isBL(48) ? inLeft - rBL * getXVal(48) + 1 + blX : 0; y: isBL(48) ? inBottom + blY : 0; width: isBL(48) ? rBL * getXVal(48) + blW : 0; height: isBL(48) ? rBL * getYo(48) + blH : 0 }
    Region { x: isBL(49) ? inLeft - rBL * getXVal(49) + 1 + blX : 0; y: isBL(49) ? inBottom + blY : 0; width: isBL(49) ? rBL * getXVal(49) + blW : 0; height: isBL(49) ? rBL * getYo(49) + blH : 0 }
    Region { x: isBL(50) ? inLeft - rBL * getXVal(50) + 1 + blX : 0; y: isBL(50) ? inBottom + blY : 0; width: isBL(50) ? rBL * getXVal(50) + blW : 0; height: isBL(50) ? rBL * getYo(50) + blH : 0 }
    Region { x: isBL(51) ? inLeft - rBL * getXVal(51) + 1 + blX : 0; y: isBL(51) ? inBottom + blY : 0; width: isBL(51) ? rBL * getXVal(51) + blW : 0; height: isBL(51) ? rBL * getYo(51) + blH : 0 }
    Region { x: isBL(52) ? inLeft - rBL * getXVal(52) + 1 + blX : 0; y: isBL(52) ? inBottom + blY : 0; width: isBL(52) ? rBL * getXVal(52) + blW : 0; height: isBL(52) ? rBL * getYo(52) + blH : 0 }
    Region { x: isBL(53) ? inLeft - rBL * getXVal(53) + 1 + blX : 0; y: isBL(53) ? inBottom + blY : 0; width: isBL(53) ? rBL * getXVal(53) + blW : 0; height: isBL(53) ? rBL * getYo(53) + blH : 0 }
    Region { x: isBL(54) ? inLeft - rBL * getXVal(54) + 1 + blX : 0; y: isBL(54) ? inBottom + blY : 0; width: isBL(54) ? rBL * getXVal(54) + blW : 0; height: isBL(54) ? rBL * getYo(54) + blH : 0 }
    Region { x: isBL(55) ? inLeft - rBL * getXVal(55) + 1 + blX : 0; y: isBL(55) ? inBottom + blY : 0; width: isBL(55) ? rBL * getXVal(55) + blW : 0; height: isBL(55) ? rBL * getYo(55) + blH : 0 }
    Region { x: isBL(56) ? inLeft - rBL * getXVal(56) + 1 + blX : 0; y: isBL(56) ? inBottom + blY : 0; width: isBL(56) ? rBL * getXVal(56) + blW : 0; height: isBL(56) ? rBL * getYo(56) + blH : 0 }
    Region { x: isBL(57) ? inLeft - rBL * getXVal(57) + 1 + blX : 0; y: isBL(57) ? inBottom + blY : 0; width: isBL(57) ? rBL * getXVal(57) + blW : 0; height: isBL(57) ? rBL * getYo(57) + blH : 0 }
    Region { x: isBL(58) ? inLeft - rBL * getXVal(58) + 1 + blX : 0; y: isBL(58) ? inBottom + blY : 0; width: isBL(58) ? rBL * getXVal(58) + blW : 0; height: isBL(58) ? rBL * getYo(58) + blH : 0 }
    Region { x: isBL(59) ? inLeft - rBL * getXVal(59) + 1 + blX : 0; y: isBL(59) ? inBottom + blY : 0; width: isBL(59) ? rBL * getXVal(59) + blW : 0; height: isBL(59) ? rBL * getYo(59) + blH : 0 }
    Region { x: isBL(60) ? inLeft - rBL * getXVal(60) + 1 + blX : 0; y: isBL(60) ? inBottom + blY : 0; width: isBL(60) ? rBL * getXVal(60) + blW : 0; height: isBL(60) ? rBL * getYo(60) + blH : 0 }
    Region { x: isBL(61) ? inLeft - rBL * getXVal(61) + 1 + blX : 0; y: isBL(61) ? inBottom + blY : 0; width: isBL(61) ? rBL * getXVal(61) + blW : 0; height: isBL(61) ? rBL * getYo(61) + blH : 0 }
    Region { x: isBL(62) ? inLeft - rBL * getXVal(62) + 1 + blX : 0; y: isBL(62) ? inBottom + blY : 0; width: isBL(62) ? rBL * getXVal(62) + blW : 0; height: isBL(62) ? rBL * getYo(62) + blH : 0 }
    Region { x: isBL(63) ? inLeft - rBL * getXVal(63) + 1 + blX : 0; y: isBL(63) ? inBottom + blY : 0; width: isBL(63) ? rBL * getXVal(63) + blW : 0; height: isBL(63) ? rBL * getYo(63) + blH : 0 }
    Region { x: isBL(64) ? inLeft - rBL * getXVal(64) + 1 + blX : 0; y: isBL(64) ? inBottom + blY : 0; width: isBL(64) ? rBL * getXVal(64) + blW : 0; height: isBL(64) ? rBL * getYo(64) + blH : 0 }
    Region { x: isBL(65) ? inLeft - rBL * getXVal(65) + 1 + blX : 0; y: isBL(65) ? inBottom + blY : 0; width: isBL(65) ? rBL * getXVal(65) + blW : 0; height: isBL(65) ? rBL * getYo(65) + blH : 0 }
    Region { x: isBL(66) ? inLeft - rBL * getXVal(66) + 1 + blX : 0; y: isBL(66) ? inBottom + blY : 0; width: isBL(66) ? rBL * getXVal(66) + blW : 0; height: isBL(66) ? rBL * getYo(66) + blH : 0 }
    Region { x: isBL(67) ? inLeft - rBL * getXVal(67) + 1 + blX : 0; y: isBL(67) ? inBottom + blY : 0; width: isBL(67) ? rBL * getXVal(67) + blW : 0; height: isBL(67) ? rBL * getYo(67) + blH : 0 }
    Region { x: isBL(68) ? inLeft - rBL * getXVal(68) + 1 + blX : 0; y: isBL(68) ? inBottom + blY : 0; width: isBL(68) ? rBL * getXVal(68) + blW : 0; height: isBL(68) ? rBL * getYo(68) + blH : 0 }
    Region { x: isBL(69) ? inLeft - rBL * getXVal(69) + 1 + blX : 0; y: isBL(69) ? inBottom + blY : 0; width: isBL(69) ? rBL * getXVal(69) + blW : 0; height: isBL(69) ? rBL * getYo(69) + blH : 0 }
    Region { x: isBL(70) ? inLeft - rBL * getXVal(70) + 1 + blX : 0; y: isBL(70) ? inBottom + blY : 0; width: isBL(70) ? rBL * getXVal(70) + blW : 0; height: isBL(70) ? rBL * getYo(70) + blH : 0 }
    Region { x: isBL(71) ? inLeft - rBL * getXVal(71) + 1 + blX : 0; y: isBL(71) ? inBottom + blY : 0; width: isBL(71) ? rBL * getXVal(71) + blW : 0; height: isBL(71) ? rBL * getYo(71) + blH : 0 }
    Region { x: isBL(72) ? inLeft - rBL * getXVal(72) + 1 + blX : 0; y: isBL(72) ? inBottom + blY : 0; width: isBL(72) ? rBL * getXVal(72) + blW : 0; height: isBL(72) ? rBL * getYo(72) + blH : 0 }
    Region { x: isBL(73) ? inLeft - rBL * getXVal(73) + 1 + blX : 0; y: isBL(73) ? inBottom + blY : 0; width: isBL(73) ? rBL * getXVal(73) + blW : 0; height: isBL(73) ? rBL * getYo(73) + blH : 0 }
    Region { x: isBL(74) ? inLeft - rBL * getXVal(74) + 1 + blX : 0; y: isBL(74) ? inBottom + blY : 0; width: isBL(74) ? rBL * getXVal(74) + blW : 0; height: isBL(74) ? rBL * getYo(74) + blH : 0 }
    Region { x: isBL(75) ? inLeft - rBL * getXVal(75) + 1 + blX : 0; y: isBL(75) ? inBottom + blY : 0; width: isBL(75) ? rBL * getXVal(75) + blW : 0; height: isBL(75) ? rBL * getYo(75) + blH : 0 }
    Region { x: isBL(76) ? inLeft - rBL * getXVal(76) + 1 + blX : 0; y: isBL(76) ? inBottom + blY : 0; width: isBL(76) ? rBL * getXVal(76) + blW : 0; height: isBL(76) ? rBL * getYo(76) + blH : 0 }
    Region { x: isBL(77) ? inLeft - rBL * getXVal(77) + 1 + blX : 0; y: isBL(77) ? inBottom + blY : 0; width: isBL(77) ? rBL * getXVal(77) + blW : 0; height: isBL(77) ? rBL * getYo(77) + blH : 0 }
    Region { x: isBL(78) ? inLeft - rBL * getXVal(78) + 1 + blX : 0; y: isBL(78) ? inBottom + blY : 0; width: isBL(78) ? rBL * getXVal(78) + blW : 0; height: isBL(78) ? rBL * getYo(78) + blH : 0 }
    Region { x: isBL(79) ? inLeft - rBL * getXVal(79) + 1 + blX : 0; y: isBL(79) ? inBottom + blY : 0; width: isBL(79) ? rBL * getXVal(79) + blW : 0; height: isBL(79) ? rBL * getYo(79) + blH : 0 }
    Region { x: isBL(80) ? inLeft - rBL * getXVal(80) + 1 + blX : 0; y: isBL(80) ? inBottom + blY : 0; width: isBL(80) ? rBL * getXVal(80) + blW : 0; height: isBL(80) ? rBL * getYo(80) + blH : 0 }
    Region { x: isBL(81) ? inLeft - rBL * getXVal(81) + 1 + blX : 0; y: isBL(81) ? inBottom + blY : 0; width: isBL(81) ? rBL * getXVal(81) + blW : 0; height: isBL(81) ? rBL * getYo(81) + blH : 0 }
    Region { x: isBL(82) ? inLeft - rBL * getXVal(82) + 1 + blX : 0; y: isBL(82) ? inBottom + blY : 0; width: isBL(82) ? rBL * getXVal(82) + blW : 0; height: isBL(82) ? rBL * getYo(82) + blH : 0 }
    Region { x: isBL(83) ? inLeft - rBL * getXVal(83) + 1 + blX : 0; y: isBL(83) ? inBottom + blY : 0; width: isBL(83) ? rBL * getXVal(83) + blW : 0; height: isBL(83) ? rBL * getYo(83) + blH : 0 }
    Region { x: isBL(84) ? inLeft - rBL * getXVal(84) + 1 + blX : 0; y: isBL(84) ? inBottom + blY : 0; width: isBL(84) ? rBL * getXVal(84) + blW : 0; height: isBL(84) ? rBL * getYo(84) + blH : 0 }
    Region { x: isBL(85) ? inLeft - rBL * getXVal(85) + 1 + blX : 0; y: isBL(85) ? inBottom + blY : 0; width: isBL(85) ? rBL * getXVal(85) + blW : 0; height: isBL(85) ? rBL * getYo(85) + blH : 0 }
    Region { x: isBL(86) ? inLeft - rBL * getXVal(86) + 1 + blX : 0; y: isBL(86) ? inBottom + blY : 0; width: isBL(86) ? rBL * getXVal(86) + blW : 0; height: isBL(86) ? rBL * getYo(86) + blH : 0 }
    Region { x: isBL(87) ? inLeft - rBL * getXVal(87) + 1 + blX : 0; y: isBL(87) ? inBottom + blY : 0; width: isBL(87) ? rBL * getXVal(87) + blW : 0; height: isBL(87) ? rBL * getYo(87) + blH : 0 }
    Region { x: isBL(88) ? inLeft - rBL * getXVal(88) + 1 + blX : 0; y: isBL(88) ? inBottom + blY : 0; width: isBL(88) ? rBL * getXVal(88) + blW : 0; height: isBL(88) ? rBL * getYo(88) + blH : 0 }
    Region { x: isBL(89) ? inLeft - rBL * getXVal(89) + 1 + blX : 0; y: isBL(89) ? inBottom + blY : 0; width: isBL(89) ? rBL * getXVal(89) + blW : 0; height: isBL(89) ? rBL * getYo(89) + blH : 0 }
    Region { x: isBL(90) ? inLeft - rBL * getXVal(90) + 1 + blX : 0; y: isBL(90) ? inBottom + blY : 0; width: isBL(90) ? rBL * getXVal(90) + blW : 0; height: isBL(90) ? rBL * getYo(90) + blH : 0 }
    Region { x: isBL(91) ? inLeft - rBL * getXVal(91) + 1 + blX : 0; y: isBL(91) ? inBottom + blY : 0; width: isBL(91) ? rBL * getXVal(91) + blW : 0; height: isBL(91) ? rBL * getYo(91) + blH : 0 }
    Region { x: isBL(92) ? inLeft - rBL * getXVal(92) + 1 + blX : 0; y: isBL(92) ? inBottom + blY : 0; width: isBL(92) ? rBL * getXVal(92) + blW : 0; height: isBL(92) ? rBL * getYo(92) + blH : 0 }
    Region { x: isBL(93) ? inLeft - rBL * getXVal(93) + 1 + blX : 0; y: isBL(93) ? inBottom + blY : 0; width: isBL(93) ? rBL * getXVal(93) + blW : 0; height: isBL(93) ? rBL * getYo(93) + blH : 0 }
    Region { x: isBL(94) ? inLeft - rBL * getXVal(94) + 1 + blX : 0; y: isBL(94) ? inBottom + blY : 0; width: isBL(94) ? rBL * getXVal(94) + blW : 0; height: isBL(94) ? rBL * getYo(94) + blH : 0 }
    Region { x: isBL(95) ? inLeft - rBL * getXVal(95) + 1 + blX : 0; y: isBL(95) ? inBottom + blY : 0; width: isBL(95) ? rBL * getXVal(95) + blW : 0; height: isBL(95) ? rBL * getYo(95) + blH : 0 }
    Region { x: isBL(96) ? inLeft - rBL * getXVal(96) + 1 + blX : 0; y: isBL(96) ? inBottom + blY : 0; width: isBL(96) ? rBL * getXVal(96) + blW : 0; height: isBL(96) ? rBL * getYo(96) + blH : 0 }
    Region { x: isBL(97) ? inLeft - rBL * getXVal(97) + 1 + blX : 0; y: isBL(97) ? inBottom + blY : 0; width: isBL(97) ? rBL * getXVal(97) + blW : 0; height: isBL(97) ? rBL * getYo(97) + blH : 0 }
    Region { x: isBL(98) ? inLeft - rBL * getXVal(98) + 1 + blX : 0; y: isBL(98) ? inBottom + blY : 0; width: isBL(98) ? rBL * getXVal(98) + blW : 0; height: isBL(98) ? rBL * getYo(98) + blH : 0 }
    Region { x: isBL(99) ? inLeft - rBL * getXVal(99) + 1 + blX : 0; y: isBL(99) ? inBottom + blY : 0; width: isBL(99) ? rBL * getXVal(99) + blW : 0; height: isBL(99) ? rBL * getYo(99) + blH : 0 }
    Region { x: isBL(100) ? inLeft - rBL * getXVal(100) + 1 + blX : 0; y: isBL(100) ? inBottom + blY : 0; width: isBL(100) ? rBL * getXVal(100) + blW : 0; height: isBL(100) ? rBL * getYo(100) + blH : 0 }

    Region { x: isBR(1) ? inRight + brX : 0; y: isBR(1) ? inBottom + brY : 0; width: isBR(1) ? rBR * getXVal(1) + brW : 0; height: isBR(1) ? rBR * getYo(1) + brH : 0 }
    Region { x: isBR(2) ? inRight + brX : 0; y: isBR(2) ? inBottom + brY : 0; width: isBR(2) ? rBR * getXVal(2) + brW : 0; height: isBR(2) ? rBR * getYo(2) + brH : 0 }
    Region { x: isBR(3) ? inRight + brX : 0; y: isBR(3) ? inBottom + brY : 0; width: isBR(3) ? rBR * getXVal(3) + brW : 0; height: isBR(3) ? rBR * getYo(3) + brH : 0 }
    Region { x: isBR(4) ? inRight + brX : 0; y: isBR(4) ? inBottom + brY : 0; width: isBR(4) ? rBR * getXVal(4) + brW : 0; height: isBR(4) ? rBR * getYo(4) + brH : 0 }
    Region { x: isBR(5) ? inRight + brX : 0; y: isBR(5) ? inBottom + brY : 0; width: isBR(5) ? rBR * getXVal(5) + brW : 0; height: isBR(5) ? rBR * getYo(5) + brH : 0 }
    Region { x: isBR(6) ? inRight + brX : 0; y: isBR(6) ? inBottom + brY : 0; width: isBR(6) ? rBR * getXVal(6) + brW : 0; height: isBR(6) ? rBR * getYo(6) + brH : 0 }
    Region { x: isBR(7) ? inRight + brX : 0; y: isBR(7) ? inBottom + brY : 0; width: isBR(7) ? rBR * getXVal(7) + brW : 0; height: isBR(7) ? rBR * getYo(7) + brH : 0 }
    Region { x: isBR(8) ? inRight + brX : 0; y: isBR(8) ? inBottom + brY : 0; width: isBR(8) ? rBR * getXVal(8) + brW : 0; height: isBR(8) ? rBR * getYo(8) + brH : 0 }
    Region { x: isBR(9) ? inRight + brX : 0; y: isBR(9) ? inBottom + brY : 0; width: isBR(9) ? rBR * getXVal(9) + brW : 0; height: isBR(9) ? rBR * getYo(9) + brH : 0 }
    Region { x: isBR(10) ? inRight + brX : 0; y: isBR(10) ? inBottom + brY : 0; width: isBR(10) ? rBR * getXVal(10) + brW : 0; height: isBR(10) ? rBR * getYo(10) + brH : 0 }
    Region { x: isBR(11) ? inRight + brX : 0; y: isBR(11) ? inBottom + brY : 0; width: isBR(11) ? rBR * getXVal(11) + brW : 0; height: isBR(11) ? rBR * getYo(11) + brH : 0 }
    Region { x: isBR(12) ? inRight + brX : 0; y: isBR(12) ? inBottom + brY : 0; width: isBR(12) ? rBR * getXVal(12) + brW : 0; height: isBR(12) ? rBR * getYo(12) + brH : 0 }
    Region { x: isBR(13) ? inRight + brX : 0; y: isBR(13) ? inBottom + brY : 0; width: isBR(13) ? rBR * getXVal(13) + brW : 0; height: isBR(13) ? rBR * getYo(13) + brH : 0 }
    Region { x: isBR(14) ? inRight + brX : 0; y: isBR(14) ? inBottom + brY : 0; width: isBR(14) ? rBR * getXVal(14) + brW : 0; height: isBR(14) ? rBR * getYo(14) + brH : 0 }
    Region { x: isBR(15) ? inRight + brX : 0; y: isBR(15) ? inBottom + brY : 0; width: isBR(15) ? rBR * getXVal(15) + brW : 0; height: isBR(15) ? rBR * getYo(15) + brH : 0 }
    Region { x: isBR(16) ? inRight + brX : 0; y: isBR(16) ? inBottom + brY : 0; width: isBR(16) ? rBR * getXVal(16) + brW : 0; height: isBR(16) ? rBR * getYo(16) + brH : 0 }
    Region { x: isBR(17) ? inRight + brX : 0; y: isBR(17) ? inBottom + brY : 0; width: isBR(17) ? rBR * getXVal(17) + brW : 0; height: isBR(17) ? rBR * getYo(17) + brH : 0 }
    Region { x: isBR(18) ? inRight + brX : 0; y: isBR(18) ? inBottom + brY : 0; width: isBR(18) ? rBR * getXVal(18) + brW : 0; height: isBR(18) ? rBR * getYo(18) + brH : 0 }
    Region { x: isBR(19) ? inRight + brX : 0; y: isBR(19) ? inBottom + brY : 0; width: isBR(19) ? rBR * getXVal(19) + brW : 0; height: isBR(19) ? rBR * getYo(19) + brH : 0 }
    Region { x: isBR(20) ? inRight + brX : 0; y: isBR(20) ? inBottom + brY : 0; width: isBR(20) ? rBR * getXVal(20) + brW : 0; height: isBR(20) ? rBR * getYo(20) + brH : 0 }
    Region { x: isBR(21) ? inRight + brX : 0; y: isBR(21) ? inBottom + brY : 0; width: isBR(21) ? rBR * getXVal(21) + brW : 0; height: isBR(21) ? rBR * getYo(21) + brH : 0 }
    Region { x: isBR(22) ? inRight + brX : 0; y: isBR(22) ? inBottom + brY : 0; width: isBR(22) ? rBR * getXVal(22) + brW : 0; height: isBR(22) ? rBR * getYo(22) + brH : 0 }
    Region { x: isBR(23) ? inRight + brX : 0; y: isBR(23) ? inBottom + brY : 0; width: isBR(23) ? rBR * getXVal(23) + brW : 0; height: isBR(23) ? rBR * getYo(23) + brH : 0 }
    Region { x: isBR(24) ? inRight + brX : 0; y: isBR(24) ? inBottom + brY : 0; width: isBR(24) ? rBR * getXVal(24) + brW : 0; height: isBR(24) ? rBR * getYo(24) + brH : 0 }
    Region { x: isBR(25) ? inRight + brX : 0; y: isBR(25) ? inBottom + brY : 0; width: isBR(25) ? rBR * getXVal(25) + brW : 0; height: isBR(25) ? rBR * getYo(25) + brH : 0 }
    Region { x: isBR(26) ? inRight + brX : 0; y: isBR(26) ? inBottom + brY : 0; width: isBR(26) ? rBR * getXVal(26) + brW : 0; height: isBR(26) ? rBR * getYo(26) + brH : 0 }
    Region { x: isBR(27) ? inRight + brX : 0; y: isBR(27) ? inBottom + brY : 0; width: isBR(27) ? rBR * getXVal(27) + brW : 0; height: isBR(27) ? rBR * getYo(27) + brH : 0 }
    Region { x: isBR(28) ? inRight + brX : 0; y: isBR(28) ? inBottom + brY : 0; width: isBR(28) ? rBR * getXVal(28) + brW : 0; height: isBR(28) ? rBR * getYo(28) + brH : 0 }
    Region { x: isBR(29) ? inRight + brX : 0; y: isBR(29) ? inBottom + brY : 0; width: isBR(29) ? rBR * getXVal(29) + brW : 0; height: isBR(29) ? rBR * getYo(29) + brH : 0 }
    Region { x: isBR(30) ? inRight + brX : 0; y: isBR(30) ? inBottom + brY : 0; width: isBR(30) ? rBR * getXVal(30) + brW : 0; height: isBR(30) ? rBR * getYo(30) + brH : 0 }
    Region { x: isBR(31) ? inRight + brX : 0; y: isBR(31) ? inBottom + brY : 0; width: isBR(31) ? rBR * getXVal(31) + brW : 0; height: isBR(31) ? rBR * getYo(31) + brH : 0 }
    Region { x: isBR(32) ? inRight + brX : 0; y: isBR(32) ? inBottom + brY : 0; width: isBR(32) ? rBR * getXVal(32) + brW : 0; height: isBR(32) ? rBR * getYo(32) + brH : 0 }
    Region { x: isBR(33) ? inRight + brX : 0; y: isBR(33) ? inBottom + brY : 0; width: isBR(33) ? rBR * getXVal(33) + brW : 0; height: isBR(33) ? rBR * getYo(33) + brH : 0 }
    Region { x: isBR(34) ? inRight + brX : 0; y: isBR(34) ? inBottom + brY : 0; width: isBR(34) ? rBR * getXVal(34) + brW : 0; height: isBR(34) ? rBR * getYo(34) + brH : 0 }
    Region { x: isBR(35) ? inRight + brX : 0; y: isBR(35) ? inBottom + brY : 0; width: isBR(35) ? rBR * getXVal(35) + brW : 0; height: isBR(35) ? rBR * getYo(35) + brH : 0 }
    Region { x: isBR(36) ? inRight + brX : 0; y: isBR(36) ? inBottom + brY : 0; width: isBR(36) ? rBR * getXVal(36) + brW : 0; height: isBR(36) ? rBR * getYo(36) + brH : 0 }
    Region { x: isBR(37) ? inRight + brX : 0; y: isBR(37) ? inBottom + brY : 0; width: isBR(37) ? rBR * getXVal(37) + brW : 0; height: isBR(37) ? rBR * getYo(37) + brH : 0 }
    Region { x: isBR(38) ? inRight + brX : 0; y: isBR(38) ? inBottom + brY : 0; width: isBR(38) ? rBR * getXVal(38) + brW : 0; height: isBR(38) ? rBR * getYo(38) + brH : 0 }
    Region { x: isBR(39) ? inRight + brX : 0; y: isBR(39) ? inBottom + brY : 0; width: isBR(39) ? rBR * getXVal(39) + brW : 0; height: isBR(39) ? rBR * getYo(39) + brH : 0 }
    Region { x: isBR(40) ? inRight + brX : 0; y: isBR(40) ? inBottom + brY : 0; width: isBR(40) ? rBR * getXVal(40) + brW : 0; height: isBR(40) ? rBR * getYo(40) + brH : 0 }
    Region { x: isBR(41) ? inRight + brX : 0; y: isBR(41) ? inBottom + brY : 0; width: isBR(41) ? rBR * getXVal(41) + brW : 0; height: isBR(41) ? rBR * getYo(41) + brH : 0 }
    Region { x: isBR(42) ? inRight + brX : 0; y: isBR(42) ? inBottom + brY : 0; width: isBR(42) ? rBR * getXVal(42) + brW : 0; height: isBR(42) ? rBR * getYo(42) + brH : 0 }
    Region { x: isBR(43) ? inRight + brX : 0; y: isBR(43) ? inBottom + brY : 0; width: isBR(43) ? rBR * getXVal(43) + brW : 0; height: isBR(43) ? rBR * getYo(43) + brH : 0 }
    Region { x: isBR(44) ? inRight + brX : 0; y: isBR(44) ? inBottom + brY : 0; width: isBR(44) ? rBR * getXVal(44) + brW : 0; height: isBR(44) ? rBR * getYo(44) + brH : 0 }
    Region { x: isBR(45) ? inRight + brX : 0; y: isBR(45) ? inBottom + brY : 0; width: isBR(45) ? rBR * getXVal(45) + brW : 0; height: isBR(45) ? rBR * getYo(45) + brH : 0 }
    Region { x: isBR(46) ? inRight + brX : 0; y: isBR(46) ? inBottom + brY : 0; width: isBR(46) ? rBR * getXVal(46) + brW : 0; height: isBR(46) ? rBR * getYo(46) + brH : 0 }
    Region { x: isBR(47) ? inRight + brX : 0; y: isBR(47) ? inBottom + brY : 0; width: isBR(47) ? rBR * getXVal(47) + brW : 0; height: isBR(47) ? rBR * getYo(47) + brH : 0 }
    Region { x: isBR(48) ? inRight + brX : 0; y: isBR(48) ? inBottom + brY : 0; width: isBR(48) ? rBR * getXVal(48) + brW : 0; height: isBR(48) ? rBR * getYo(48) + brH : 0 }
    Region { x: isBR(49) ? inRight + brX : 0; y: isBR(49) ? inBottom + brY : 0; width: isBR(49) ? rBR * getXVal(49) + brW : 0; height: isBR(49) ? rBR * getYo(49) + brH : 0 }
    Region { x: isBR(50) ? inRight + brX : 0; y: isBR(50) ? inBottom + brY : 0; width: isBR(50) ? rBR * getXVal(50) + brW : 0; height: isBR(50) ? rBR * getYo(50) + brH : 0 }
    Region { x: isBR(51) ? inRight + brX : 0; y: isBR(51) ? inBottom + brY : 0; width: isBR(51) ? rBR * getXVal(51) + brW : 0; height: isBR(51) ? rBR * getYo(51) + brH : 0 }
    Region { x: isBR(52) ? inRight + brX : 0; y: isBR(52) ? inBottom + brY : 0; width: isBR(52) ? rBR * getXVal(52) + brW : 0; height: isBR(52) ? rBR * getYo(52) + brH : 0 }
    Region { x: isBR(53) ? inRight + brX : 0; y: isBR(53) ? inBottom + brY : 0; width: isBR(53) ? rBR * getXVal(53) + brW : 0; height: isBR(53) ? rBR * getYo(53) + brH : 0 }
    Region { x: isBR(54) ? inRight + brX : 0; y: isBR(54) ? inBottom + brY : 0; width: isBR(54) ? rBR * getXVal(54) + brW : 0; height: isBR(54) ? rBR * getYo(54) + brH : 0 }
    Region { x: isBR(55) ? inRight + brX : 0; y: isBR(55) ? inBottom + brY : 0; width: isBR(55) ? rBR * getXVal(55) + brW : 0; height: isBR(55) ? rBR * getYo(55) + brH : 0 }
    Region { x: isBR(56) ? inRight + brX : 0; y: isBR(56) ? inBottom + brY : 0; width: isBR(56) ? rBR * getXVal(56) + brW : 0; height: isBR(56) ? rBR * getYo(56) + brH : 0 }
    Region { x: isBR(57) ? inRight + brX : 0; y: isBR(57) ? inBottom + brY : 0; width: isBR(57) ? rBR * getXVal(57) + brW : 0; height: isBR(57) ? rBR * getYo(57) + brH : 0 }
    Region { x: isBR(58) ? inRight + brX : 0; y: isBR(58) ? inBottom + brY : 0; width: isBR(58) ? rBR * getXVal(58) + brW : 0; height: isBR(58) ? rBR * getYo(58) + brH : 0 }
    Region { x: isBR(59) ? inRight + brX : 0; y: isBR(59) ? inBottom + brY : 0; width: isBR(59) ? rBR * getXVal(59) + brW : 0; height: isBR(59) ? rBR * getYo(59) + brH : 0 }
    Region { x: isBR(60) ? inRight + brX : 0; y: isBR(60) ? inBottom + brY : 0; width: isBR(60) ? rBR * getXVal(60) + brW : 0; height: isBR(60) ? rBR * getYo(60) + brH : 0 }
    Region { x: isBR(61) ? inRight + brX : 0; y: isBR(61) ? inBottom + brY : 0; width: isBR(61) ? rBR * getXVal(61) + brW : 0; height: isBR(61) ? rBR * getYo(61) + brH : 0 }
    Region { x: isBR(62) ? inRight + brX : 0; y: isBR(62) ? inBottom + brY : 0; width: isBR(62) ? rBR * getXVal(62) + brW : 0; height: isBR(62) ? rBR * getYo(62) + brH : 0 }
    Region { x: isBR(63) ? inRight + brX : 0; y: isBR(63) ? inBottom + brY : 0; width: isBR(63) ? rBR * getXVal(63) + brW : 0; height: isBR(63) ? rBR * getYo(63) + brH : 0 }
    Region { x: isBR(64) ? inRight + brX : 0; y: isBR(64) ? inBottom + brY : 0; width: isBR(64) ? rBR * getXVal(64) + brW : 0; height: isBR(64) ? rBR * getYo(64) + brH : 0 }
    Region { x: isBR(65) ? inRight + brX : 0; y: isBR(65) ? inBottom + brY : 0; width: isBR(65) ? rBR * getXVal(65) + brW : 0; height: isBR(65) ? rBR * getYo(65) + brH : 0 }
    Region { x: isBR(66) ? inRight + brX : 0; y: isBR(66) ? inBottom + brY : 0; width: isBR(66) ? rBR * getXVal(66) + brW : 0; height: isBR(66) ? rBR * getYo(66) + brH : 0 }
    Region { x: isBR(67) ? inRight + brX : 0; y: isBR(67) ? inBottom + brY : 0; width: isBR(67) ? rBR * getXVal(67) + brW : 0; height: isBR(67) ? rBR * getYo(67) + brH : 0 }
    Region { x: isBR(68) ? inRight + brX : 0; y: isBR(68) ? inBottom + brY : 0; width: isBR(68) ? rBR * getXVal(68) + brW : 0; height: isBR(68) ? rBR * getYo(68) + brH : 0 }
    Region { x: isBR(69) ? inRight + brX : 0; y: isBR(69) ? inBottom + brY : 0; width: isBR(69) ? rBR * getXVal(69) + brW : 0; height: isBR(69) ? rBR * getYo(69) + brH : 0 }
    Region { x: isBR(70) ? inRight + brX : 0; y: isBR(70) ? inBottom + brY : 0; width: isBR(70) ? rBR * getXVal(70) + brW : 0; height: isBR(70) ? rBR * getYo(70) + brH : 0 }
    Region { x: isBR(71) ? inRight + brX : 0; y: isBR(71) ? inBottom + brY : 0; width: isBR(71) ? rBR * getXVal(71) + brW : 0; height: isBR(71) ? rBR * getYo(71) + brH : 0 }
    Region { x: isBR(72) ? inRight + brX : 0; y: isBR(72) ? inBottom + brY : 0; width: isBR(72) ? rBR * getXVal(72) + brW : 0; height: isBR(72) ? rBR * getYo(72) + brH : 0 }
    Region { x: isBR(73) ? inRight + brX : 0; y: isBR(73) ? inBottom + brY : 0; width: isBR(73) ? rBR * getXVal(73) + brW : 0; height: isBR(73) ? rBR * getYo(73) + brH : 0 }
    Region { x: isBR(74) ? inRight + brX : 0; y: isBR(74) ? inBottom + brY : 0; width: isBR(74) ? rBR * getXVal(74) + brW : 0; height: isBR(74) ? rBR * getYo(74) + brH : 0 }
    Region { x: isBR(75) ? inRight + brX : 0; y: isBR(75) ? inBottom + brY : 0; width: isBR(75) ? rBR * getXVal(75) + brW : 0; height: isBR(75) ? rBR * getYo(75) + brH : 0 }
    Region { x: isBR(76) ? inRight + brX : 0; y: isBR(76) ? inBottom + brY : 0; width: isBR(76) ? rBR * getXVal(76) + brW : 0; height: isBR(76) ? rBR * getYo(76) + brH : 0 }
    Region { x: isBR(77) ? inRight + brX : 0; y: isBR(77) ? inBottom + brY : 0; width: isBR(77) ? rBR * getXVal(77) + brW : 0; height: isBR(77) ? rBR * getYo(77) + brH : 0 }
    Region { x: isBR(78) ? inRight + brX : 0; y: isBR(78) ? inBottom + brY : 0; width: isBR(78) ? rBR * getXVal(78) + brW : 0; height: isBR(78) ? rBR * getYo(78) + brH : 0 }
    Region { x: isBR(79) ? inRight + brX : 0; y: isBR(79) ? inBottom + brY : 0; width: isBR(79) ? rBR * getXVal(79) + brW : 0; height: isBR(79) ? rBR * getYo(79) + brH : 0 }
    Region { x: isBR(80) ? inRight + brX : 0; y: isBR(80) ? inBottom + brY : 0; width: isBR(80) ? rBR * getXVal(80) + brW : 0; height: isBR(80) ? rBR * getYo(80) + brH : 0 }
    Region { x: isBR(81) ? inRight + brX : 0; y: isBR(81) ? inBottom + brY : 0; width: isBR(81) ? rBR * getXVal(81) + brW : 0; height: isBR(81) ? rBR * getYo(81) + brH : 0 }
    Region { x: isBR(82) ? inRight + brX : 0; y: isBR(82) ? inBottom + brY : 0; width: isBR(82) ? rBR * getXVal(82) + brW : 0; height: isBR(82) ? rBR * getYo(82) + brH : 0 }
    Region { x: isBR(83) ? inRight + brX : 0; y: isBR(83) ? inBottom + brY : 0; width: isBR(83) ? rBR * getXVal(83) + brW : 0; height: isBR(83) ? rBR * getYo(83) + brH : 0 }
    Region { x: isBR(84) ? inRight + brX : 0; y: isBR(84) ? inBottom + brY : 0; width: isBR(84) ? rBR * getXVal(84) + brW : 0; height: isBR(84) ? rBR * getYo(84) + brH : 0 }
    Region { x: isBR(85) ? inRight + brX : 0; y: isBR(85) ? inBottom + brY : 0; width: isBR(85) ? rBR * getXVal(85) + brW : 0; height: isBR(85) ? rBR * getYo(85) + brH : 0 }
    Region { x: isBR(86) ? inRight + brX : 0; y: isBR(86) ? inBottom + brY : 0; width: isBR(86) ? rBR * getXVal(86) + brW : 0; height: isBR(86) ? rBR * getYo(86) + brH : 0 }
    Region { x: isBR(87) ? inRight + brX : 0; y: isBR(87) ? inBottom + brY : 0; width: isBR(87) ? rBR * getXVal(87) + brW : 0; height: isBR(87) ? rBR * getYo(87) + brH : 0 }
    Region { x: isBR(88) ? inRight + brX : 0; y: isBR(88) ? inBottom + brY : 0; width: isBR(88) ? rBR * getXVal(88) + brW : 0; height: isBR(88) ? rBR * getYo(88) + brH : 0 }
    Region { x: isBR(89) ? inRight + brX : 0; y: isBR(89) ? inBottom + brY : 0; width: isBR(89) ? rBR * getXVal(89) + brW : 0; height: isBR(89) ? rBR * getYo(89) + brH : 0 }
    Region { x: isBR(90) ? inRight + brX : 0; y: isBR(90) ? inBottom + brY : 0; width: isBR(90) ? rBR * getXVal(90) + brW : 0; height: isBR(90) ? rBR * getYo(90) + brH : 0 }
    Region { x: isBR(91) ? inRight + brX : 0; y: isBR(91) ? inBottom + brY : 0; width: isBR(91) ? rBR * getXVal(91) + brW : 0; height: isBR(91) ? rBR * getYo(91) + brH : 0 }
    Region { x: isBR(92) ? inRight + brX : 0; y: isBR(92) ? inBottom + brY : 0; width: isBR(92) ? rBR * getXVal(92) + brW : 0; height: isBR(92) ? rBR * getYo(92) + brH : 0 }
    Region { x: isBR(93) ? inRight + brX : 0; y: isBR(93) ? inBottom + brY : 0; width: isBR(93) ? rBR * getXVal(93) + brW : 0; height: isBR(93) ? rBR * getYo(93) + brH : 0 }
    Region { x: isBR(94) ? inRight + brX : 0; y: isBR(94) ? inBottom + brY : 0; width: isBR(94) ? rBR * getXVal(94) + brW : 0; height: isBR(94) ? rBR * getYo(94) + brH : 0 }
    Region { x: isBR(95) ? inRight + brX : 0; y: isBR(95) ? inBottom + brY : 0; width: isBR(95) ? rBR * getXVal(95) + brW : 0; height: isBR(95) ? rBR * getYo(95) + brH : 0 }
    Region { x: isBR(96) ? inRight + brX : 0; y: isBR(96) ? inBottom + brY : 0; width: isBR(96) ? rBR * getXVal(96) + brW : 0; height: isBR(96) ? rBR * getYo(96) + brH : 0 }
    Region { x: isBR(97) ? inRight + brX : 0; y: isBR(97) ? inBottom + brY : 0; width: isBR(97) ? rBR * getXVal(97) + brW : 0; height: isBR(97) ? rBR * getYo(97) + brH : 0 }
    Region { x: isBR(98) ? inRight + brX : 0; y: isBR(98) ? inBottom + brY : 0; width: isBR(98) ? rBR * getXVal(98) + brW : 0; height: isBR(98) ? rBR * getYo(98) + brH : 0 }
    Region { x: isBR(99) ? inRight + brX : 0; y: isBR(99) ? inBottom + brY : 0; width: isBR(99) ? rBR * getXVal(99) + brW : 0; height: isBR(99) ? rBR * getYo(99) + brH : 0 }
    Region { x: isBR(100) ? inRight + brX : 0; y: isBR(100) ? inBottom + brY : 0; width: isBR(100) ? rBR * getXVal(100) + brW : 0; height: isBR(100) ? rBR * getYo(100) + brH : 0 }
}
