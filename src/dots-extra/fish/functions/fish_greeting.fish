function fish_greeting
    if command -q fastfetch
        # The full logo is about 50 columns wide and 30 lines tall, and wraps the details in a narrow
        # terminal: use the small one below 110 columns.
        set -l logo_args
        set -l cols (string match -r '^[0-9]+$' -- "$COLUMNS"); or set cols (tput cols 2>/dev/null)
        if string match -qr '^[0-9]+$' -- "$cols"; and test "$cols" -lt 110
            set logo_args --logo-type small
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
