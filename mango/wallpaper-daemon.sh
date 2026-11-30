#!/usr/bin/env bash
# Apply a random wallpaper at startup, then re-randomize on every
# suspend/resume transition. Started once from mango (exec-once).
#
# Uses `busctl wait` rather than `dbus-monitor`: this system denies system-bus
# eavesdropping, which dbus-monitor relies on, so dbus-monitor never receives
# the signal. `busctl wait` uses an ordinary sd-bus signal subscription (no
# special privilege) and reliably receives the broadcast.
#
# logind emits PrepareForSleep twice per cycle: (true) just before sleeping and
# (false) right after resuming. busctl wait doesn't expose the argument, so we
# simply re-randomize on each edge — the visible effect is a fresh wallpaper
# after resume (wallpaper.sh also avoids repeating the previous pick).

HERE="$(dirname "$(readlink -f "$0")")"
WP="$HERE/wallpaper.sh"

# Initial wallpaper on login.
"$WP"

while :; do
    if busctl --system wait /org/freedesktop/login1 \
            org.freedesktop.login1.Manager PrepareForSleep >/dev/null 2>&1; then
        "$WP"
    else
        # Subscription failed unexpectedly; back off so we don't spin.
        sleep 5
    fi
done
