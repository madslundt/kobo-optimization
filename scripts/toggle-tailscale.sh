#!/bin/sh
# Run with cmd_spawn so Wi-Fi and the VPN can take longer than the menu timeout.
DIR=/mnt/onboard/.adds/kobo-cwa
TS=/usr/bin/tailscale
MODE=${1:-}
ENDPOINT=${2:-}
exec > /mnt/onboard/tailscale-toggle.log 2>&1
[ -n "$ENDPOINT" ] || { echo "Missing library address."; exit 1; }
case "$MODE" in
    up)
        echo "Connecting. Keep Wi-Fi on..."
        if ! "$TS" status --json >/dev/null 2>&1; then
            /usr/local/tailscale/boot.sh >/dev/null 2>&1
            sleep 2
        fi
        timeout 45 "$TS" up
        ;;
    down) "$TS" down ;;
    *) exit 1 ;;
esac
status=$?
if [ "$status" -ne 0 ]; then
    echo "Tailscale failed. Library address unchanged."
    exit "$status"
fi
sh "$DIR/switch-api.sh" "$ENDPOINT" || { echo "Library update failed."; exit 1; }
printf '%s\n' "$MODE" > "$DIR/tailscale-mode" || exit 1
echo "Tailscale $MODE."
if [ "$MODE" = up ]; then
    "$TS" ip -4
    if [ -f "$DIR/test-cwa-network.sh" ]; then
        echo "Checking library. Open CWA Test Results."
        sh "$DIR/test-cwa-network.sh"
    fi
fi
