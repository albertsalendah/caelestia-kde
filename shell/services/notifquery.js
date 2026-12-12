.pragma library

// What a notification search looks at. The three fields arrive already flattened by
// NotifData, so this is a pure predicate: no list, no config, nothing a test cannot run.
function matches(appName, summary, body, query) {
    var needle = String(query ?? "").trim().toLowerCase();
    if (needle === "")
        return true;

    return [appName, summary, body].some(function (field) {
        return String(field ?? "").toLowerCase().includes(needle);
    });
}

// Chromium-based browsers lead a site's notification body with its origin
// (`<a href="https://web.whatsapp.com/">web.whatsapp.com</a>` and a blank
// line), which pushes the message itself down. The first label must start
// with a letter and the TLD must be at least two letters, so text such as
// `1.2.3\nrelease notes` or `U.S\nmarkets rallied` is left alone.
var ORIGIN_PREFIX = /^\s*(?:<a\b[^>]*>\s*)?[a-z][a-z0-9-]*(?:\.[a-z0-9-]+)*\.[a-z]{2,}(?::\d+)?\/?[ \t]*(?:<\/a>)?[ \t]*(?:\r?\n|<br\s*\/?>)+\s*/i;

// Desktop-entry is the stable id (google-chrome, chrome-<pwa>-Default,
// org.chromium.Chromium). App names are localized and web apps often
// report their own name, so they are only a fallback when the hint is
// missing, and only for the browser's own product name.
var CHROMIUM_ENTRY = /(^|[-_.])(google-?chrome|chrom(e|ium)|brave|vivaldi|microsoft-?edge|msedge)([-_.]|$)/i;
var CHROMIUM_APP_NAME = /^(google chrome|chromium|chrome|brave|microsoft edge|msedge|vivaldi|ungoogled chromium)( |$)/i;

function isChromiumSender(appName, desktopEntry) {
    var entry = String(desktopEntry ?? "").trim();
    if (entry)
        return CHROMIUM_ENTRY.test(entry);
    return CHROMIUM_APP_NAME.test(String(appName ?? "").trim());
}

function stripOrigin(raw) {
    if (!raw)
        return "";

    var stripped = String(raw).replace(ORIGIN_PREFIX, "");
    return stripped.length > 0 ? stripped : raw;
}

