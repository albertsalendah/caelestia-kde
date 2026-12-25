function fish_greeting
    # The Caelestia banner above the fetch, as in the dots' own greeting.
    echo -ne '\x1b[38;5;16m' # the scheme's primary colour
    echo '     ______           __          __  _       '
    echo '    / ____/___ ____  / /__  _____/ /_(_)___ _ '
    echo '   / /   / __ `/ _ \/ / _ \/ ___/ __/ / __ `/ '
    echo '  / /___/ /_/ /  __/ /  __(__  ) /_/ / /_/ /  '
    echo '  \____/\__,_/\___/_/\___/____/\__/_/\__,_/   '
    set_color normal

    if command -q fastfetch
        # The full logo is about 55 columns wide and 21 lines tall, and wraps the details in a narrow
        # terminal. Below 110 columns CachyOS gets the same drawing smaller (70% below 110 columns,
        # 50% below 90; files next to the config. Their colours 1 and 2 come from the fastfetch
        # config like the full logo's, colour 3 is the dark one the full logo uses for its shadow),
        # and any other distro its own small logo.
        set -l logo_args
        set -l cols (string match -r '^[0-9]+$' -- "$COLUMNS"); or set cols (tput cols 2>/dev/null)
        if string match -qr '^[0-9]+$' -- "$cols"; and test "$cols" -lt 110
            set -l narrow_logo "$HOME/.config/fastfetch/cachyos-narrow.txt"
            test "$cols" -lt 90; and set narrow_logo "$HOME/.config/fastfetch/cachyos-tiny.txt"
            if test -r /etc/os-release; and grep -Eq '^ID="?cachyos"?$' /etc/os-release; and test -r "$narrow_logo"
                set logo_args --logo-type file --logo "$narrow_logo" --logo-color-3 black
            else
                set logo_args --logo-type small
            end
        end
        set -l scheme_file "$HOME/.local/state/caelestia/scheme.json"
        if set -q XDG_STATE_HOME; and test -n "$XDG_STATE_HOME"
            set scheme_file "$XDG_STATE_HOME/caelestia/scheme.json"
        end
        set -l rose_pine "$HOME/.config/fastfetch/rose-pine.jsonc"
        set -l rose_pine_dawn "$HOME/.config/fastfetch/rose-pine-dawn.jsonc"
        if test -r "$scheme_file"; and grep -Eq '"mode"[[:space:]]*:[[:space:]]*"dark"' "$scheme_file"; and test -f "$rose_pine"
            fastfetch -c "$rose_pine" $logo_args
        else if test -r "$scheme_file"; and grep -Eq '"mode"[[:space:]]*:[[:space:]]*"light"' "$scheme_file"; and test -f "$rose_pine_dawn"
            fastfetch -c "$rose_pine_dawn" $logo_args
        else
            fastfetch $logo_args
        end
    end
end
