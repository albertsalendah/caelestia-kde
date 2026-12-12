.pragma library

// KWin announces its wl_output globals in connector order, not in KDE's primary
// order, and that announcement order can change across sleep/wake. KScreen knows the
// real order: it gives the primary output the lowest non-zero priority, with 0 for
// outputs that are not part of the layout.
function primaryOutput(outputs) {
    let best = null;

    for (const output of outputs || []) {
        if (!output || !output.connected || !output.enabled)
            continue;

        const priority = output.priority || 0;
        if (priority <= 0)
            continue;

        if (!best || priority < best.priority)
            best = output;
    }

    return best;
}

function primaryName(outputs) {
    return primaryOutput(outputs)?.name ?? "";
}
