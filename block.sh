#!/bin/bash
# System-wide site blocker for macOS via /etc/hosts.
# Hits every browser and app, and still works with a VPN, because lookups check the hosts file first.
#
#   sudo ./block.sh                  blocklist.txt + malware/adware/spam (always on)
#   sudo ./block.sh porn gambling    ...plus any of: fakenews gambling porn social
#   sudo ./block.sh off              remove everything this script added
#
# Category lists: https://github.com/StevenBlack/hosts
# ponytail: hosts file has no wildcards, so list subdomains in blocklist.txt. Need *.domain? Use dnsmasq/NextDNS.
set -euo pipefail

HOSTS=${HOSTS:-/etc/hosts}   # override only for testing
DIR=$(cd "$(dirname "$0")" && pwd)
BEGIN='# >>> content-blocker'
END='# <<< content-blocker'
has() { case " $ARGS " in *" $1 "*) ;; *) return 1 ;; esac; }
ARGS="$*"

for a in "$@"; do
  case $a in off|fakenews|gambling|porn|social) ;; *) echo "unknown option: $a" >&2; exit 1 ;; esac
done
[ "$HOSTS" != /etc/hosts ] || [ "$(id -u)" = 0 ] || { echo "run with sudo" >&2; exit 1; }

new=$(mktemp)
trap 'rm -f "$new"' EXIT
sed "/^$BEGIN\$/,/^$END\$/d" "$HOSTS" > "$new"   # keep everything that isn't ours

if ! has off; then
  combo=   # StevenBlack names combined lists in fixed order, e.g. alternates/gambling-porn/hosts
  for c in fakenews gambling porn social; do has $c && combo=${combo:+$combo-}$c; done
  list=$(curl -fsSL "https://raw.githubusercontent.com/StevenBlack/hosts/master/${combo:+alternates/$combo/}hosts")
  {
    echo "$BEGIN"
    echo "# categories: ${combo:-none}"   # read by the GUI to show current state
    # own list: block IPv4 + IPv6, add www. for bare domains
    awk 'NF && $1 !~ /^#/ { d = tolower($1); n = split(d, p, ".")
           print "0.0.0.0 " d; print ":: " d
           if (n == 2) { print "0.0.0.0 www." d; print ":: www." d } }' "$DIR/blocklist.txt"
    # downloaded list is untrusted: keep only names, force them to 0.0.0.0 so it can never redirect anything
    echo "$list" | awk '$1 == "0.0.0.0" && $2 != "0.0.0.0" && $2 != "localhost" { print "0.0.0.0", $2 }'
    echo "$END"
  } >> "$new"
fi

[ -f "$HOSTS.bak" ] || cp "$HOSTS" "$HOSTS.bak"   # one-time backup of the untouched file
cat "$new" > "$HOSTS"
dscacheutil -flushcache 2>/dev/null || true
killall -HUP mDNSResponder 2>/dev/null || true
echo "$(grep -c '^0\.0\.0\.0 ' "$HOSTS") domains blocked. Restart the browser if a site still loads (it caches DNS)."
