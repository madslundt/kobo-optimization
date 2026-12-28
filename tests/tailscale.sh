#!/bin/sh
# Exercise the real menu scripts without a Kobo or access to a tailnet.
set -eu
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
dir="$tmp/.adds/kobo-cwa"
conf="$tmp/.kobo/Kobo/Kobo eReader.conf"
mkdir -p "$dir" "$(dirname "$conf")"
for file in switch-api.sh toggle-tailscale.sh; do
    sed -e "s|/mnt/onboard|$tmp|g" -e "s|/usr/bin/tailscale|$tmp/tailscale|g" \
        -e "s|/usr/local/tailscale/boot.sh|$tmp/boot.sh|g" \
        "scripts/$file" > "$dir/$file"
done
cat > "$tmp/tailscale" <<'STUB'
#!/bin/sh
case "$1" in
    status|ip) exit 0 ;;
    up|down) exit "${RESULT:-0}" ;;
    *) exit 99 ;;
esac
STUB
printf '#!/bin/sh\nshift\nexec "$@"\n' > "$tmp/timeout"
chmod +x "$tmp/tailscale" "$tmp/timeout"
export PATH="$tmp:$PATH"

lan=http://local:8083
vpn=http://remote:8083
cat > "$conf" <<END
[OneStoreServices]
api_endpoint=$lan/kobo/example
reading_services_host=$lan
image_host=$lan
image_url_template=$lan/kobo/example/{width}
image_url_quality_template=$lan/kobo/example/{quality}
other=$lan
END
cp "$conf" "$tmp/original"
toggle() {
    sh "$dir/toggle-tailscale.sh" "$1" "$2/kobo/example"
}
grep -q ':Tailscale:cmd_spawn:sh /mnt/onboard/.adds/kobo-cwa/toggle-tailscale.sh up ' config
grep -q ':Tailscale Down:cmd_spawn:sh /mnt/onboard/.adds/kobo-cwa/toggle-tailscale.sh down ' config
if (export RESULT=1; toggle up "$vpn"); then exit 1; fi
cmp "$conf" "$tmp/original"
[ ! -e "$dir/tailscale-mode" ]
toggle up "$vpn"
[ "$(grep -c "=$vpn" "$conf")" = 5 ]
grep -qx "other=$lan" "$conf"
grep -qi reboot "$tmp/tailscale-toggle.log"
! grep -q example "$tmp/tailscale-toggle.log" || exit 1
sh "$dir/switch-api.sh" --sync
grep -qx "active_api_endpoint=$vpn/kobo/example" "$conf"
toggle up "$vpn"
! grep -qi reboot "$tmp/tailscale-toggle.log" || exit 1
toggle down "$lan"
grep -qx down "$dir/tailscale-mode"
grep -qx "api_endpoint=$lan/kobo/example" "$conf"
grep -qi reboot "$tmp/tailscale-toggle.log"
echo "Tailscale switch tests passed."

# Install the optional check after testing both toggles without it.
sed -e "s|/mnt/onboard|$tmp|g" -e "s|/usr/bin/tailscale|$tmp/tailscale|g" \
    -e "s|WORK=/tmp/|WORK=$tmp/|g" scripts/test-cwa-network.sh > "$dir/test-cwa-network.sh"
cat > "$tmp/curl" <<'STUB'
#!/bin/sh
while [ "$1" != -o ]; do shift; done
case "$3" in
    http://remote:8083/kobo/example/v1/initialization) echo 'http://remote:8083' > "$2" ;;
    http://remote:8083/kobo/example/download/42/kepub) echo "${BODY:-PK}" > "$2" ;;
    *) exit 22 ;;
esac
STUB
chmod +x "$tmp/curl"
log="$tmp/cwa-network-test.log"
toggle up "$vpn"
grep -q 'Library reachable' "$log"
sed 's/^BOOK_ID=""/BOOK_ID="42"/' "$dir/test-cwa-network.sh" > "$tmp/test.sh"
mv "$tmp/test.sh" "$dir/test-cwa-network.sh"
toggle up "$vpn"
grep -q 'PASS: Book downloaded' "$log"
if BODY=html sh "$dir/test-cwa-network.sh"; then exit 1; fi
grep -q 'Invalid book data' "$log"
! grep -q example "$log" || exit 1
[ -z "$(find "$tmp" -type d -name 'cwa-network-test-*')" ]
echo "CWA download tests passed."
