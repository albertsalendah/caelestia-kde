# This fork and upstream

This branch (`independent-session`) is `caelestia-kde/caelestia` (formerly `ladybug-me/caelestia-kde`; the old address still redirects) plus an independent
KWin + Caelestia session, Nexus pages, and installer changes. Upstream is merged in, never
rebased onto, so each sync is one merge and the next one only brings what is new.

## Syncing with upstream

```bash
git remote add upstream https://github.com/caelestia-kde/caelestia.git   # once
git fetch upstream --tags
git checkout -b sync-<tag> independent-session
git merge <tag>                      # a release tag, not a moving branch
# resolve, then: bash tests/run-tests.sh and the scripts in .github/scripts
```

## Where the fork changes files that upstream also changes

When a merge conflicts, it is almost always in one of these. Take upstream's structure and
re-attach the fork's part.

| File | What the fork adds |
|---|---|
| `installer/tui/Runner.cpp` | the step "Install independent session" (`scripts/12-independent-session.sh`), the only fork change left in the installer's C++ |
| `installer/distro/fedora/packages.sh` | the session package set (`SESSION_PACKAGES`, the `session` group, System Settings, PipeWire and Bluetooth switches), under Fedora's package names, as `installer/distro/arch/packages.sh` has it |
| `installer/data/menu.json` | the Packages, Applications and "Theming for other apps" menus |
| `src/bin/caelestia-color`, `src/dots-extra/fish/config.fish`, `src/matugen/README.md` | terminals reached over SSH and Konsole are not sent the palette; `theme.enableKonsole` is off unless set, so Konsole keeps its own colours |
| `scripts/08-build-shell.sh`, `scripts/10-autostart.sh` | with the independent session `plasmashellrc` and `kscreenlockerrc` are not written (the lock screen package is selected by the Caelestia session through `PLASMA_DEFAULT_SHELL`); other installs keep the old self-heal |
| `uninstall.sh` | the boot target set by the session step on a minimal Fedora install is set back, with the SDDM flag |
| `scripts/09-system-tweaks.sh` | the OSD, panel and splash tweaks are skipped with the independent session (`scripts/lib/independent-session.sh`) |
| `src/bin/caelestia-color` | `apply_kde_directly`: without `plasma-apply-colorscheme` (plasma-workspace) the scheme is merged into kdeglobals and `KGlobalSettings.notifyChange` is sent |
| `shell/modules/launcher/Content.qml`, `shell/modules/session/Content.qml`, the lock screen's `Session.qml`, `shell/plugin/src/Caelestia/Services/sessionmanager.cpp` (`stopCaelestiaSession`; upstream's C++ logout asks `org.kde.Shutdown` first) | logout in the Caelestia session (the `caelestia-session-active` marker exists) stops `graphical-session.target` and skips `org.kde.Shutdown`; elsewhere it uses `org.kde.Shutdown` and falls back to the target when that is missing |
| `src/kde/shells/caelestia.desktop/contents/lockscreen/LockScreenUi.qml`, `components/Session.qml`, `components/PasswordPill.qml` | no import of `org.kde.plasma.private.sessions`, `org.kde.plasma.private.keyboardindicator` or `org.kde.plasma.workspace.components` (all plasma-workspace): Caps Lock comes from the keyboard LED (`CapsLockState.qml`), the layout button from KWin's `org.kde.keyboard` (`KeyboardLayoutState.qml`), the session actions from logind and the display manager (`Session.qml`, probe + `LockScreenHelpers.js`) |
| lock screen QML (`LockScreenUi.qml`, `components/DinoGame.qml`, `GreetingPill.qml`, `NotifDock.qml`, `PasswordPill.qml`, `Session.qml`, `WeatherCard.qml`) and the SDDM theme's `SessionPicker.qml` | every `Text` in the Rubik font (`LockScreenConfig.fontBody`) has `renderType: Text.NativeRendering`: with the default renderer on Qt 6.11 that text comes out blank |
| `scripts/12-independent-session.sh`, `uninstall.sh` | on a machine without plasma-workspace (Fedora, or Arch with the stand-in package) step 12 builds the vendored `src/xembed-sni-proxy` and installs `caelestia-xembedsniproxy` and a `plasma-xembedsniproxy.service` under `/usr/local`; uninstall removes them |
| `scripts/arch-plasma-stub.sh`, `scripts/lib/plasma-stub.sh`, `installer/distro/arch/packages.sh` | Arch: a machine without `plasma-workspace` gets the small stand-in package (built from pacman's cache, a pacman hook keeps it current) before the package transaction; `CAELESTIA_ARCH_PLASMA_STUB=false` keeps the real package |
| `src/session/pam.d/*`, `src/kde/shells/caelestia.desktop/contents/lockscreen/LockScreenUi.qml` | the lock screen's PAM services written on Fedora when `plasma-workspace` is absent (it ships them); the lock screen draws the shell's wallpaper when KDE's wallpaper plugin is missing |
| `installer/distro/fedora/packages.sh`, `installer/distro/debian/packages.sh` | no `foot` in the shell packages (Konsole is the terminal, as on Arch); on Fedora the custom fonts step fetches only missing fonts and refreshes only the user's font folder, without the stdbuf preload |
| `installer/distro/fedora/packages.sh`, `scripts/12-independent-session.sh`, `installer/tui/main.cpp`, `uninstall.sh` | Fedora's session set has `plasma-integration` and no `plasma-workspace`; step 12 hides the Plasma entry only when `plasma-workspace` is installed (and removes its own hiding file when it is gone); the installer's and `uninstall.sh`'s logout fall back like the shell's |
| `scripts/04-deploy-kde.sh` | the cliphist unit is wanted by `graphical-session.target`; the runner keeps the `wl-paste` watchers alive when `wl-clip-persist` cannot start (Fedora's 0.4.1 speaks wlr-data-control only) |
| `shell/modules/dashboard/Wrapper.qml` | a new profile picture runs `shell/scripts/sync_greeter.sh`, so the login screen shows it |
| `src/sddm/themes/full/components/SessionPicker.qml` | the list and the label are built each time a session appears (`refresh()`), not once at completion; the label is anchored and drawn natively so it shows on Qt 6.11 |
| `src/sddm/themes/full/components/Avatar.qml` | the Image gets its `source` from the candidate list (upstream never set it) |
| `src/sddm/themes/full/components/RandomQuote.qml` | the quote uses `config.text`, not white |
| `src/sddm/themes/full/Main.qml`, `components/PasswordInput.qml`, `components/NetworkStatus.qml`, `components/BlurWrapper.qml` | the login screen's Caps Lock message (under the session picker; state from SDDM's `keyboard` and from the typed letters), the big card in the taskbar panels' colour (surfaceContainer) with frosted boxes (a tint of the text colour, an edge line, the session list solid), password dots in the scheme's text colour, and the quote tile replaced by `NetworkStatus` (default route, Wi-Fi quality, speed, read from `/proc/net`); `RandomQuote.qml` stays in the tree, unused |
| `shell/modules/background/DesktopContextMenu.qml`, `shell/services/ContextMenuStore.qml`, `shell/components/controls/Menu.qml` | upstream v3.0.0 has its own "Create New" (templates, placement, inline rename), so the fork's Folder/Text File version is gone; kept from the fork: `Menu.clampSpan` (menus stay inside their window) and `ContextMenuStore.mergeDefaults` (a new default entry goes after its predecessor); Nexus no longer offers "Show KDE Desktop" |
| `src/sddm/sync.sh`, `shell/scripts/sync_greeter.sh`, `shell/services/Displays.qml` | the login screen follows the monitors that are on: `sync.sh` copies the user's `~/.config/kwinoutputconfig.json` into the greeter user's config folder (sddm or plasmalogin; `--display` does only that), and the Display settings run `sync_greeter.sh --display` once a change has settled |
| `scripts/lib/file-manager.sh`, `scripts/12-independent-session.sh` | the program that opens folders: step 12 saves a default for `inode/directory` with `xdg-mime` (Dolphin or another installed file manager, never an image viewer or an editor) only when the user's own `mimeapps.list` has none; `Menu.modal` lets the Create New flyout leave clicks to the menu it opens from |
| `scripts/05-sddm-theme.sh` | `install_greeter_icon_font` copies the Material Symbols font to `/usr/local/share/fonts/caelestia` when only the user's home has it (Fedora, Debian), so the greeter's icons are not boxes |
| `scripts/lib/install-fs.sh` | upstream's own since v2.8.0 and v3.0.0 (the `contained` layout for the login theme, copying beside the destination and renaming over it); the fork carries nothing of its own here; at a merge read every caller of both helpers |
| `scripts/setup.sh` | the compiled installer is reused only when its stamp (`tui.version` plus a hash of `installer/tui` and `installer/data`) matches the sources: `installer_stamp`, `compiled_installer_is_current` |
| `scripts/06-services.sh`, `07-kde-apps.sh`, `08-build-shell.sh` | Bluetooth, ydotoold clean-up, KDE apps and the KDE Connect firewall rules, stale `m3shapes` record |
| `src/bin/caelestia-update`, `caelestia-check-updates`, `shell/services/UpdateChecker.qml` | an install made from a fork follows that fork's repository and branch (`resolve_update_source`) and the opt-in system upgrade (`CAELESTIA_UPDATE_SYSTEM`); a run with no terminal (the shell's headless update) keeps the first sudo answer in a private kernel keyring (`enter_private_keyring`, `use_cached_askpass`, `mark_sudo_answer_good`, `release_sudo_answer`, needs `keyutils`) so it asks once: upstream's sudo shim, priming and exit trap use `CAELESTIA_ASKPASS` when it is set, and the fork's block above the test-source guard holds the helpers |
| `shell/modules/nexus/pages/UpdatesPage.qml`, `Launch.qml` | the system upgrade switch (its `env CAELESTIA_UPDATE_SYSTEM=1` prefix is added in `UpdateChecker.updaterArgs`, so the headless run, the terminal run and the copied command all carry it); the channel row says "Updates from <fork>" for a fork install; terminal launches go through `Launch.terminalCommandFor` (terminals that need a flag get it), and the logout button stops `graphical-session.target` first in the Caelestia session; v3.0.0: `caelestia-check-updates` reads the fork through `resolve_update_source` and `UPDATE_HISTORY_FORK`, and `SOURCE|` lines tell the shell. The run itself is upstream's (v2.7.6): headless with a progress pane, the terminal as the backup |
| `shell/services/DockManager.qml`, `shell/components/widgets/DockItem.qml`, `shell/modules/bar/popouts/DockHover.qml` | a file dragged from another app onto a dock icon raises that app's window after 500 ms (`DockManager.raiseForDrag`, started by the `DropArea` of `DockItem`, so the bar's dock and the floating dock both do it; the drop area ignores a drag with no `source`); the hover popup is a compact row per window when live previews are off (`root.compact`) |
| `shell/modules/launcher/items/ClipItem.qml`, `shell/utils/scripts/clipfiles.js` | copied files in the clipboard history (the launcher list and the clipboard panel both use `ClipItem`): one chip per file, a thumbnail or the kind's icon and the name, in a strip that scrolls sideways (upstream shows the `file:///` text); `clipfiles.js` is the fork's own helper; at a merge keep the `isFiles` branches of `ClipItem` |
| `shell/plugin/src/Caelestia/Services/bluetoothagent.{hpp,cpp}`, `shell/modules/BluetoothPairingPrompts.qml`, `shell/services/NotifData.qml`, `shell/services/Notifs.qml`, `shell/modules/notifications/Notification.qml` | the session's Bluetooth pairing agent (KDE's lives in `kded6`, which does not run here, and BlueZ refuses a device that needs a passkey confirmed when no agent answers): registers `org.bluez.Agent1` as the default agent, and `BluetoothPairingPrompts` shows each question as a shell notification whose buttons are the answer; `startExpanded` and `expireTimeout` on shell notifications keep such a prompt open and expanded; all fork code, so a merge only needs the three notification files checked |
| `shell/shell.qml` | writes `$XDG_RUNTIME_DIR/caelestia-shell-ready` for the login splash |
| `PageCompRegistry.qml`, `PageRowIndex.qml` | the Display, Power and Splash pages |
| `shell/plugin/src/Caelestia/Services/pipewirestreamwatcher.cpp`, `pipewirestreamwatcher.hpp`, `shell/services/StreamMonitor.qml` | the PipeWire thread of the "do not disturb while streaming" helper starts only while that setting is on (property `enabled`, bound in `StreamMonitor`), and `CAELESTIA_STREAM_WATCHER=0` keeps it off; upstream starts it when the shell starts |
| `shell/modules/drawers/Exclusions.qml`, `shell/plugin/src/Caelestia/Config/borderconfig.hpp`, `shell/modules/nexus/pages/wallandstyle/AppearancePage.qml` | the four edge-reserving windows: one that reserves nothing is not created (each is a full Qt Quick window with its own graphics context), and `border.reserveSpace` (on by default) turns the border part of the reservation off (`borderZone` feeds upstream's `defaultBorderExclusion`) |
| `shell/modules/nexus/pages/wallandstyle/ColourSelect.qml` | the Colors page: Variants come right after the Dynamic card, then Light and Dark; each of the three is a section that opens and closes (closed to begin with); a variant shows the colors it gives (read from `scheme set --preview` when its section is first opened, parsed by `shell/utils/scripts/variantcolours.js`) instead of an icon |
| `shell/modules/bar/components/performance/PerfCpu.qml`, `PerfGpu.qml`, `PerfMemory.qml`, `PerfNetwork.qml` | the maintainer's own bar edits (commit "bar: performance widgets changes"); keep them when a merge touches these files |
| `shell/modules/nexus/pages/DisplayPage.qml`, `shell/services/Displays.qml`, `tests/test_display_page.sh` | upstream added its own, thinner Display page in 2.7.0 (one `kscreen-doctor` call per setting, HDR, a separate mode page). The fork keeps its own (layout canvas, primary, copy/extend, brightness, 15 s revert, login screen sync) and does not use `DisplayModesPage.qml`; on a merge take the fork's side. Upstream v2.7.6 added a `DisplayRevertDialog` wired in `Nexus.qml` to its own service; the fork does not use it (its page has the revert), so remove that wiring again on a merge |
| `shell/modules/nexus/PageCompRegistry.qml`, `PageRowIndex.qml` | upstream's category/page registry (v2.7.5; `PageDictionary` and `SubcategoryPane`'s cards are gone); the fork's Power page is a `Page` of System & Services and its Splash page a `Page` of Appearance; the Display entry points at the fork's page (no Display Modes sub-page); `PageRowIndex.qml` is generated: run `python3 tools/generate_settings_index.py` after changing a page |
| `shell/components/controls/Menu.qml`, `shell/modules/background/DesktopContextMenu.qml`, `shell/services/ContextMenuStore.qml` | upstream's submenu system and its own Create New; `Menu.clampSpan` keeps a menu inside its window |
| `shell/services/ContextMenuStore.qml`, `shell/modules/background/DesktopContextMenu.qml`, `shell/modules/nexus/pages/desktop/DesktopSettingsPage.qml`, `DesktopAddonsPage.qml`, `ContextMenuPage.qml`, `shell/services/DesktopLayout.qml`, `StartupTasks.qml`, `shell/services/startuptasks/06-kde-desktop-mode.sh` (deleted) | two things that needed `plasmashell` are gone: the desktop menu's "Edit Plasma Widgets" (a saved menu loses it in `migrateEntries`) and the "Disable Quickshell Desktop" switch with its startup task, which rewrote Plasma's `appletsrc`. The `disableQuickshellDesktop` key and the code that reads it are untouched (a merge stays small); `scripts/sync-kde-wallpaper-layout.sh` stays for `uninstall.sh` |
| `shell/modules/drawers/Exclusions.qml`, `shell/plugin/src/Caelestia/Config/borderconfig.hpp` | `border.reserveSpace` (`borderZone`) |
| `src/sddm/themes/full/components/SessionPicker.qml` | upstream's (names read from the session model, starts on the last session); the fork's earlier instantiator refresh is gone |
| `shell/utils/Launch.qml` | `terminalExecFlags` and `terminalCommandFor(command, terminalOverride)` (upstream v3.0.0 adds flags for Konsole only; the fork's table covers the other common terminals and takes an override); no function named `terminalCommand`, which is upstream's property |
| `scripts/02-packages.sh`, `installer/distro/*/packages.sh` | upstream installs `skwd-wall` (wallpaper switcher with a Plasma wallpaper plugin) and `plasma-audio-visualizer` (a plasmoid). The fork installs neither: they need `plasmashell`. `scripts/lib/skwd-wall.sh`, `plasma-audio-visualizer.sh` and their tests stay unused |
| `shell/plugin/src/Caelestia/Services/pipewirestreamwatcher.cpp` | `pw_deinit()` only when the watcher called `pw_init()` |

Everything else the fork adds lives in files of its own: `scripts/12-independent-session.sh`,
`scripts/lib/independent-session.sh`, `src/session/`, the Display, Power and
Splash pages and services, `shell/modules/splash/`, and the tests that go with them.

## Dropped on purpose

Upstream ran the updater in the user's terminal from 2.6; v2.7.6 runs it headless with a progress
pane in the Updates page (the updater writes `progress` and `last-update` in its state folder), the
terminal kept as the backup. The fork takes that as it is. The fork's own earlier in-app update log
and progress bar were dropped with the terminal run. The incremental build (build folders kept between updates)
stays in the update script.

## v3.0.0 merge notes

- Fork defaults of the installer: `DEFAULT_SHELL` is `fish` (upstream's default is zsh and every `setup.sh` run counts as a fresh install).
- Not taken from upstream: `skwd-wall`, `plasma-audio-visualizer`, `print-manager`, `plasma-keyboard`, the Display page's `DisplayModesPage` and `DisplayRevertDialog` (the fork's Display page stays), `IdentifyOverlay` (the Display page has its own identify).
- Gone because upstream now does it: the fork's Create New, the sound-effect expiry (sounds are played by `pw-play`; Fedora needs `pipewire-utils`), the install-fs fixes, the grid margins.
- Lock screen: upstream's face unlock is kept; the wake-up trigger needs `SessionManagement` (a Plasma module) and is not wired, Sleep/Hibernate stop a running scan instead.
