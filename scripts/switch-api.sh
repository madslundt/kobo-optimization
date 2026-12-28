#!/bin/sh
set -eu
CONF="/mnt/onboard/.kobo/Kobo/Kobo eReader.conf"
CURRENT=$(sed -n 's/^api_endpoint=//p' "$CONF" | head -n 1)
ACTIVE=$(sed -n 's/^active_api_endpoint=//p' "$CONF" | head -n 1)
[ -n "$CURRENT" ] || { echo "Missing api_endpoint."; exit 1; }
ACTIVE=${ACTIVE:-$CURRENT}
ENDPOINT=${1:-}
if [ "$ENDPOINT" = "--sync" ]; then
    ACTIVE=$CURRENT
    ENDPOINT=$CURRENT
elif [ -z "$ENDPOINT" ]; then
    exit 1
fi

# Nickel also caches the library and cover addresses during initialization.
# Replace only the old CWA origin on known service keys.
tmp="$CONF.tmp.$$"
trap 'rm -f "$tmp"' EXIT
awk -v old="${CURRENT%%/kobo/*}" -v new="${ENDPOINT%%/kobo/*}" \
    -v endpoint="$ENDPOINT" -v active="$ACTIVE" '
    /^active_api_endpoint=/ { next }
    /^api_endpoint=/ {
        print "active_api_endpoint=" active
        print "api_endpoint=" endpoint
        next
    }
    /^(image_host|image_url_template|image_url_quality_template|reading_services_host)=/ {
        key = substr($0, 1, index($0, "="))
        val = substr($0, length(key) + 1)
        if (val == old || index(val, old "/") == 1)
            $0 = key new substr(val, length(old) + 1)
    }
    { print }
' "$CONF" > "$tmp"
if ! cmp -s "$tmp" "$CONF"; then
    mv "$tmp" "$CONF"
fi
if [ "$ACTIVE" != "$ENDPOINT" ]; then
    echo "Library address changed. Reboot your Kobo to apply it."
fi
