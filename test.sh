#!/bin/bash
# Runs block.sh against a copy of the hosts file (needs network, not sudo).
set -euo pipefail
cd "$(dirname "$0")"
t=$(mktemp); trap 'rm -f "$t" "$t.bak"' EXIT
printf '127.0.0.1 localhost\n10.0.0.5 myserver\n' > "$t"
orig=$(cat "$t")

HOSTS=$t ./block.sh porn >/dev/null
grep -qx '0.0.0.0 4chan.org' "$t"   || { echo "FAIL: 4chan not blocked"; exit 1; }
grep -qx ':: www.4chan.org' "$t"    || { echo "FAIL: www/ipv6 missing"; exit 1; }
grep -qx '10.0.0.5 myserver' "$t"   || { echo "FAIL: user entry lost"; exit 1; }
grep -qx '# categories: porn' "$t"  || { echo "FAIL: state line missing"; exit 1; }
porn=$(wc -l < "$t")

HOSTS=$t ./block.sh >/dev/null      # re-run must replace, not stack
[ "$(grep -c '^# >>> content-blocker$' "$t")" = 1 ] || { echo "FAIL: block duplicated"; exit 1; }
[ "$(wc -l < "$t")" -lt "$porn" ]   || { echo "FAIL: porn category not switched off"; exit 1; }

HOSTS=$t ./block.sh off >/dev/null
[ "$(cat "$t")" = "$orig" ]         || { echo "FAIL: off did not restore"; exit 1; }
echo PASS
