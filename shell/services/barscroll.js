.pragma library

function isVolumeHalf(pos, length, invert) {
    var leading = pos < length / 2;
    return invert ? !leading : leading;
}
