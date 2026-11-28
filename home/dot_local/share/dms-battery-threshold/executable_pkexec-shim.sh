#!/bin/sh
set -eu

real_pkexec=/usr/bin/pkexec

# DMS "Apply to hardware" calls: pkexec sh -c '<threshold script>'.
# Redirect only that exact shape to the validated helper. Everything else
# goes to the real pkexec untouched.
if [ "$#" -eq 3 ] && [ "$1" = "sh" ] && [ "$2" = "-c" ]; then
    case "$3" in
        *"/sys/class/power_supply/BAT"*charge_control_end_threshold*echo*)
            exec "$real_pkexec" /usr/local/libexec/dms-battery-threshold
            ;;
    esac
fi

exec "$real_pkexec" "$@"
