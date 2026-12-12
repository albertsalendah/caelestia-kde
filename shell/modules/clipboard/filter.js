.pragma library

// The panel's filter: a plain case-insensitive match on the preview text, so a
// pasted command or a paragraph is found by any word it contains.
function filterEntries(entries, query) {
    const needle = String(query ?? "").trim().toLowerCase();
    const list = entries ?? [];
    if (!needle)
        return list;
    return list.filter(entry => String(entry?.preview ?? "").toLowerCase().includes(needle));
}
