.pragma library

// The mini theme feeds the password buffer from raw key events. Control keys can
// carry one-character text too (Enter is "\r", Tab is "\t", Escape is "\u001b"),
// so text length alone is not enough to decide whether the key typed something.
// Without this filter the first key that dismisses the welcome screen - including
// the key that wakes the display - lands in the password field as a character.
function isPrintable(text) {
    if (!text || text.length !== 1)
        return false;

    const code = text.charCodeAt(0);
    return code >= 0x20 && code !== 0x7f;
}

function firstInputText(text) {
    return isPrintable(text) ? text : "";
}
