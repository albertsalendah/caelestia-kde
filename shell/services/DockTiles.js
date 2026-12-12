.pragma library

function build(spec) {
    const grouping = spec.grouping || "combined";
    const matches = spec.matches;
    const resolve = spec.resolve;
    const activeAddress = spec.activeAddress || "";
    const toplevels = spec.toplevels || [];
    let tiles = (spec.pinned || []).map(entry => ({
        id: entry.id,
        appClass: entry.id.replace(".desktop", ""),
        entry: entry,
        iconName: entry.id,
        isPinned: true,
        pid: 0,
        toplevels: []
    }));

    for (const toplevel of toplevels) {
        const appClass = toplevel.class || toplevel.initialClass;
        if (!appClass)
            continue;
        if (appClass.toLowerCase().includes("xwaylandvideobridge"))
            continue;

        let found = false;
        let pinnedCapped = false;

        if (grouping !== "ungrouped") {
            for (const tile of tiles) {
                if (!matches(appClass, tile))
                    continue;

                if (grouping === "pinnedFirst" && tile.isPinned && tile.toplevels.length > 0) {
                    pinnedCapped = true;
                } else {
                    tile.toplevels.push(toplevel);
                    found = true;
                }
                break;
            }
        }

        if (!found) {
            const described = resolve(appClass, toplevel) || {};
            tiles.push({
                id: (grouping === "ungrouped" || pinnedCapped) ? `${appClass}#${toplevel.address || toplevel.pid || 0}` : appClass,
                appClass: appClass,
                entry: described.entry ?? null,
                iconName: described.iconName ?? appClass,
                isPinned: false,
                pid: toplevel.pid || 0,
                toplevels: [toplevel]
            });
        }
    }

    const launching = Object.assign({}, spec.launching || {});

    for (const tile of tiles) {
        if (tile.toplevels.length > 0) {
            delete launching[tile.appClass];
            delete launching[tile.id];
        }

        tile.isLaunching = Boolean(launching[tile.appClass] || launching[tile.id]);
        tile.focused = tile.toplevels.some(t => t.focused
            || (activeAddress !== "" && String(t.address) === activeAddress));
        tile.minimized = tile.toplevels.length > 0 && tile.toplevels.every(t => t.minimized);
    }

    tiles = orderTiles(tiles, spec.previous || []);

    return { tiles: tiles, launching: launching, signature: signatureOf(tiles) };
}

function orderTiles(tiles, previousIds) {
    const pinnedIds = tiles.filter(t => t.isPinned).map(t => t.id);
    const previousPinned = previousIds.filter(id => pinnedIds.indexOf(id) !== -1);
    const pinnedMatches = previousPinned.length === pinnedIds.length
        && previousPinned.every((id, i) => id === pinnedIds[i]);

    if (previousIds.length === 0 || !pinnedMatches)
        return tiles;

    const remaining = tiles.slice();
    const ordered = [];

    for (const id of previousIds) {
        const index = remaining.findIndex(t => t.id === id);
        if (index !== -1)
            ordered.push(remaining.splice(index, 1)[0]);
    }

    return ordered.concat(remaining);
}

function signatureOf(tiles) {
    return tiles.map(t => [
        t.id,
        t.isPinned ? 1 : 0,
        t.entry?.id ?? "",
        t.isLaunching ? 1 : 0,
        t.focused ? 1 : 0,
        t.minimized ? 1 : 0,
        t.toplevels.map(w => `${w.address}${w.focused ? "*" : ""}${w.minimized ? "m" : ""}:${w.title ?? ""}`).join(",")
    ].join("|")).join("\n");
}
