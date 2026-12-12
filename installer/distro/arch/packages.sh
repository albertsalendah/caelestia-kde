#!/usr/bin/env bash

set -uo pipefail

# shellcheck source=scripts/lib/log.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/log.sh"
# shellcheck source=scripts/lib/toolchain.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/toolchain.sh"
# shellcheck source=scripts/lib/privileges.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/privileges.sh"
# shellcheck source=scripts/lib/packages.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/packages.sh"
# shellcheck source=scripts/lib/darkly.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/darkly.sh"
# shellcheck source=scripts/lib/plasma-stub.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/plasma-stub.sh"
# shellcheck source=scripts/lib/install-fs.sh
source "${BUNDLE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)}/scripts/lib/install-fs.sh"

info "Installing Arch packages..."

INSTALL_FISH="${INSTALL_FISH:-true}"
INSTALL_PAPIRUS="${INSTALL_PAPIRUS:-true}"
INSTALL_DARKLY="${INSTALL_DARKLY:-true}"
INSTALL_SYSTEMSETTINGS="${INSTALL_SYSTEMSETTINGS:-true}"
INSTALL_PIPEWIRE="${INSTALL_PIPEWIRE:-true}"
INSTALL_BLUEDEVIL="${INSTALL_BLUEDEVIL:-true}"

if ! command -v yay >/dev/null 2>&1; then
    info "yay not found - installing..."
    caelestia_sudo pacman -S --needed --noconfirm base-devel git || true
    tmpdir="$(mktemp -d)"
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmpdir"
    (
        cd "$tmpdir" || exit 1
        makepkg -si --noconfirm
    )
    rm -rf "$tmpdir"
fi

PACKAGE_GROUP="${PACKAGE_GROUP:-all}"

CORE_PACKAGES=(
    cmake ninja ccache qt6-tools extra-cmake-modules gcc-libs glibc rsync

    wl-clipboard cliphist wl-clip-persist inotify-tools app2unit wireplumber trash-cli jq

    aubio lm_sensors libpipewire pulseaudio-qt libpulse fftw

    qt6-base qt6-declarative qt6-wayland qt6-shadertools qt6-svg
    qt6-multimedia qt6-5compat qt6-imageformats

    kglobalaccel kglobalacceld kguiaddons kwindowsystem
    kcoreaddons kconfig networkmanager-qt kpipewire kwin

    krunner baloo

    ffmpeg libqalculate libsecret ksshaskpass libx11 vulkan-headers

    protobuf openssl avahi icu
)

SHELL_PACKAGES=(
    quickshell matugen python
    eza fastfetch starship btop bash
    pciutils
)

THEME_PACKAGES=(
    adw-gtk-theme ttf-jetbrains-mono-nerd ttf-material-symbols-variable
    ttf-rubik-vf ttf-cascadia-code-nerd noto-fonts noto-fonts-cjk noto-fonts-emoji
)

UTILITY_PACKAGES=(
    fuzzel swappy ddcutil networkmanager iw imagemagick tesseract tesseract-data-eng
    satty spectacle gpu-screen-recorder slurp grim brightnessctl power-profiles-daemon
    xdg-utils sassc bat ripgrep lazygit xdg-user-dirs
)

# What the independent session (KWin + the Caelestia shell, no plasmashell) needs from KDE.
# The shell calls these directly, so they are listed here instead of relying on plasmashell's
# dependencies: plasma-workspace (plasma-apply-colorscheme, the logout service), kscreenlocker
# (the lockscreen greeter) with plasma5support (a module the lockscreen imports),
# layer-shell-qt (the SDDM Wayland greeter and the lockscreen), the portal and polkit agent,
# powerdevil (brightness, idle, lid and Keep Awake), kscreen (monitor settings page) and the
# default apps. systemsettings is optional and hosts the kscreen page.
# plasma-integration (the Qt platform theme: on a machine without it kwin_wayland itself crashes
# at start in Qt's built-in KDE theme and the session bounces back to the login screen),
# kde-cli-tools (kioclient, which the desktop icons call) and kwin (kwin_wayland and
# kwin_wayland_wrapper, which the session starts) are named because the stand-in for
# plasma-workspace (scripts/arch-plasma-stub.sh, installed first on a machine that has none)
# provides the name but brings none of the real package's dependencies.
# kdialog (the Launcher page's "Select KDE icon" runs `kdialog --geticon`) and orca (the screen reader the
# Accessibility page starts) are small, need no Plasma package and used to arrive with plasma-workspace.
# keyutils (keyctl) is what lets an update the shell starts with no terminal ask for the password once:
# caelestia-update keeps the answer in a keyring of its own for the run.
SESSION_PACKAGES=(
    plasma-workspace kscreenlocker plasma5support layer-shell-qt
    xdg-desktop-portal-kde xorg-xwayland polkit-kde-agent powerdevil kscreen
    plasma-integration kde-cli-tools kwin
    konsole dolphin ark kdialog orca keyutils
)

PACKAGES=()
case "$PACKAGE_GROUP" in
    core)   PACKAGES=("${CORE_PACKAGES[@]}") ;;
    shell)  PACKAGES=("${SHELL_PACKAGES[@]}") ;;
    themes) PACKAGES=("${THEME_PACKAGES[@]}") ;;
    utils)  PACKAGES=("${UTILITY_PACKAGES[@]}") ;;
    session) PACKAGES=("${SESSION_PACKAGES[@]}") ;;
    all|*)  PACKAGES=("${CORE_PACKAGES[@]}" "${SHELL_PACKAGES[@]}" "${THEME_PACKAGES[@]}" "${UTILITY_PACKAGES[@]}" "${SESSION_PACKAGES[@]}") ;;
esac

# Before the first transaction that can pull plasma-workspace in (powerdevil and the portal depend on it):
# a machine without it gets the stand-in, and then counts it as installed.
ensure_plasma_workspace_stub "$PACKAGE_GROUP"

if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "session" ]]; then
    if [[ "$INSTALL_SYSTEMSETTINGS" == "true" ]]; then
        PACKAGES+=(systemsettings)
    else
        info "Skipping System Settings installation by user choice."
    fi
fi

# Sound and Bluetooth for a session without Plasma's own panels: the PipeWire daemon with its
# PulseAudio and ALSA bridges (the shell already lists wireplumber, libpipewire and kpipewire), and
# bluedevil with bluez, which is what the shell's Bluetooth page and the pairing dialogs talk to.
# pipewire-pulse replaces pulseaudio, and pacman asks about that conflict, so on a machine that
# still runs pulseaudio the package is reported as failed rather than swapped without being asked.
if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "session" ]]; then
    if [[ "$INSTALL_PIPEWIRE" == "true" ]]; then
        PACKAGES+=(pipewire pipewire-pulse pipewire-alsa)
    else
        info "Skipping PipeWire installation by user choice."
    fi
    if [[ "$INSTALL_BLUEDEVIL" == "true" ]]; then
        PACKAGES+=(bluedevil bluez bluez-utils)
    else
        info "Skipping Bluetooth (bluedevil) installation by user choice."
    fi
fi

if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "shell" ]]; then
    if [[ "$INSTALL_FISH" == "true" ]]; then
        PACKAGES+=(fish)
    else
        info "Skipping Fish installation by user choice."
    fi
fi

if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "themes" ]]; then
    if [[ "$INSTALL_PAPIRUS" == "true" ]]; then
        PACKAGES+=(papirus-icon-theme)
    else
        info "Skipping Papirus icon theme installation by user choice."
    fi
fi

if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "core" ]]; then
    if cava_sdk_installed || install_cava_sdk arch; then
        info "CAVA SDK ready."
    else
        PACKAGES+=(libcava)
    fi
fi
if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "themes" ]]; then
    if [[ "$INSTALL_DARKLY" == "true" ]]; then
        PACKAGES+=(darkly-bin)
    else
        info "Skipping Darkly package installation by user choice."
    fi
fi

if grep -q '^\[caelestia-bin\]' /etc/pacman.conf 2>/dev/null; then
    info "Removing stale caelestia-bin repo entry from pacman.conf..."
    caelestia_sudo sed -i '/^\[caelestia-bin\]/,/^$/d' /etc/pacman.conf
fi

info "Installing packages (group: $PACKAGE_GROUP)..."
FAILED_PKGS=()

SOURCE_BUILD_REPOS=(
    "ttf-rubik-vf        https://github.com/googlefonts/rubik"
    "app2unit            https://github.com/Vladimir-csp/app2unit"
)

source_repo_for() {
    local name="$1" entry pkg url
    for entry in "${SOURCE_BUILD_REPOS[@]}"; do
        read -r pkg url <<<"$entry"
        if [[ "$pkg" == "$name" ]]; then
            echo "$url"
            return 0
        fi
    done
    echo ""
    return 1
}

build_from_source() {
    local pkg="$1" repo="$2" tmpdir
    tmpdir="$(mktemp -d)"
    if ! git clone --depth 1 "$repo" "$tmpdir"; then
        err "Failed to clone source for $pkg from $repo."
        rm -rf "$tmpdir"
        return 1
    fi
    (
        cd "$tmpdir" || exit 1
        if [ -f "meson.build" ]; then
            meson setup build && meson compile -C build && install_staged_tree / meson install -C build
        elif [ -f "CMakeLists.txt" ]; then
            cmake -B build && cmake --build build && install_staged_tree / cmake --install build
        elif [ -x "autogen.sh" ] || [ -f "configure.ac" ] || [ -f "configure" ]; then
            if [ -x "autogen.sh" ]; then ./autogen.sh; fi
            ./configure && make && install_staged_tree / make install
        elif [ -f "Makefile" ] || [ -f "makefile" ] || [ -f "GNUmakefile" ]; then
            make && install_staged_tree / make install
        else
            err "No recognized build system for $pkg; skipping source build."
            exit 1
        fi
    ) || {
        err "Manual build for $pkg failed."
        rm -rf "$tmpdir"
        return 1
    }
    rm -rf "$tmpdir"
    return 0
}

mapfile -t MISSING_PKGS < <(filter_missing "${PACKAGES[@]}")

if (( ${#MISSING_PKGS[@]} > 0 )); then
    if ! yay -S --needed --noconfirm "${MISSING_PKGS[@]}"; then
        info "Batch install had failures. Retrying individually..."
        for pkg in "${MISSING_PKGS[@]}"; do
            if package_present "$pkg"; then
                continue
            fi
            if ! yay -S --needed --noconfirm "$pkg"; then
                info "yay failed to install $pkg. Attempting manual build from AUR..."
                _built=no
                tmpdir="$(mktemp -d)"
                if git clone --depth 1 "https://aur.archlinux.org/${pkg}.git" "$tmpdir"; then
                    (
                        cd "$tmpdir" || exit 1
                        makepkg -si --noconfirm
                    ) && _built=yes || {
                        err "Manual build from AUR for $pkg failed."
                    }
                else
                    err "Could not fetch AUR repository for $pkg."
                fi
                rm -rf "$tmpdir"

                if [[ "$_built" != "yes" ]]; then
                    repo="$(source_repo_for "$pkg")"
                    if [[ -n "$repo" ]]; then
                        info "Compiling $pkg from source ($repo)..."
                        if build_from_source "$pkg" "$repo"; then
                            info "Built $pkg from source."
                        else
                            FAILED_PKGS+=("$pkg")
                        fi
                    else
                        err "No source repository mapping for $pkg."
                        FAILED_PKGS+=("$pkg")
                    fi
                fi
            fi
        done
    fi
else
    info "All requested packages for group $PACKAGE_GROUP are already installed."
fi

if [[ "$PACKAGE_GROUP" == "all" || "$PACKAGE_GROUP" == "themes" ]]; then
    if [[ "$INSTALL_DARKLY" == "true" ]]; then
        if ! darkly_gtk_installed; then
            info "Installing Darkly GTK theme..."
            yay -S --needed --noconfirm sassc >/dev/null 2>&1 || caelestia_sudo pacman -S --needed --noconfirm sassc >/dev/null 2>&1 || true
            install_darkly_gtk_theme || FAILED_PKGS+=("darkly-gtk")
        fi
    else
        info "Skipping Darkly GTK theme by user choice."
    fi
fi

if command -v xdg-user-dirs-update >/dev/null 2>&1; then
    xdg-user-dirs-update || true
fi

if command -v sassc >/dev/null 2>&1 && ! command -v sass >/dev/null 2>&1; then
    caelestia_sudo ln -sf /usr/bin/sassc /usr/local/bin/sass || true
fi

if [ ${#FAILED_PKGS[@]} -ne 0 ]; then
    mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/caelestia-kde"
    err "The following packages could not be installed:"
    for pkg in "${FAILED_PKGS[@]}"; do
        err "  - $pkg"
        echo "$pkg" >> "${XDG_CACHE_HOME:-$HOME/.cache}/caelestia-kde/failed_packages.txt"
    done
fi

info "Arch package installation complete."
