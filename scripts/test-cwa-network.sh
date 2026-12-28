#!/bin/sh
# Read-only test of the active network. Do not disconnect a working VPN.
# Set this to a numeric Calibre book ID to also verify a KEPUB download.
BOOK_ID=""
umask 077
exec > /mnt/onboard/cwa-network-test.log 2>&1
WORK=/tmp/cwa-network-test-$$
mkdir "$WORK" || exit 1
trap 'rm -rf "$WORK"' EXIT
API=$(sed -n 's/^api_endpoint=//p' "/mnt/onboard/.kobo/Kobo/Kobo eReader.conf" | head -n 1)
case "$API" in http://*/kobo/?*|https://*/kobo/?*) ;; *) echo "Missing CWA endpoint."; exit 1 ;; esac
BASE=${API%%/kobo/*}
HOST=${BASE#*://}
HOST=${HOST%%:*}
TS=/usr/bin/tailscale
echo "Checking $HOST at $(date +%H:%M:%S)"
"$TS" status --json 2>/dev/null | sed -n 's/.*"BackendState": *"\([^"]*\)".*/VPN: \1/p'
case "$HOST" in
    100.*)
        if "$TS" ping --c=2 --timeout=3s "$HOST" > "$WORK/ping" 2>&1 || grep -q '^pong ' "$WORK/ping"; then
            echo "Peer reachable."
        else
            echo "Peer ping failed."
        fi
        ;;
esac
fetch() {
    if command -v curl >/dev/null 2>&1; then
        curl -sS -f --connect-timeout 8 --max-time 30 -w 'HTTP %{http_code}, %{size_download} bytes\n' -o "$WORK/body" "$API/$1" 2>"$WORK/errors"
    else
        wget -T 25 -O "$WORK/body" "$API/$1" 2>"$WORK/errors"
    fi
    rc=$?
    if [ "$rc" -ne 0 ]; then
        echo "Fetch failed (exit $rc)."
        return 1
    fi
}
echo "Library initialization..."
fetch v1/initialization || exit 1
grep -Fq "$BASE" "$WORK/body" || { echo "Wrong address in response."; exit 1; }
case "$BOOK_ID" in
    "") echo "Library reachable. Set BOOK_ID to test a download."; exit 0 ;;
    *[!0-9]*) echo "BOOK_ID must be numeric."; exit 1 ;;
esac
echo "Checking book $BOOK_ID..."
fetch "download/$BOOK_ID/kepub" || exit 1
[ "$(dd if="$WORK/body" bs=1 count=2 2>/dev/null)" = PK ] || { echo "Invalid book data."; exit 1; }
echo "PASS: Book downloaded. Temporary copy removed on exit."
