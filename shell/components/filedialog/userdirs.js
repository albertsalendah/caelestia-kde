.pragma library

/// Basename of a user dir that lives under home, e.g. "Descargas" instead of
/// "Downloads" on a Spanish system. Falls back to the English name when the
/// dir is outside home or is home itself.
function nameForPath(path, home, fallback) {
    let p = String(path ?? "");
    const h = String(home ?? "");
    if (p.endsWith("/"))
        p = p.slice(0, -1);
    if (!h || !p.startsWith(h + "/"))
        return fallback;
    return p.slice(h.length + 1) || fallback;
}
