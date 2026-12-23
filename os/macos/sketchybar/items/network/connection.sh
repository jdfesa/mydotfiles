#!/usr/bin/env bash
# The connection with the default route, as key=value lines, for the network item
# and its menu. Nothing when there is none.
set -u

route=$(/sbin/route -n get default 2>/dev/null)
interface=$(awk '/interface:/ { print $2 }' <<<"$route")
[ -n "$interface" ] || exit 0

echo "interface=$interface"
awk '/gateway:/ { print "router=" $2 }' <<<"$route"
/usr/sbin/networksetup -listallhardwareports | awk -v device="$interface" '
  /^Hardware Port:/ { sub(/^Hardware Port: /, ""); port = $0 }
  $1 == "Device:" && $2 == device { print "port=" port }'
/sbin/ifconfig "$interface" | awk '
  $1 == "ether" { print "mac=" $2 }
  $1 == "inet" { print "ipv4=" $2 }
  $1 == "inet6" && $2 !~ /^fe80/ { print "ipv6=" $2 }
  /media:.*\(/ { sub(/.*\(/, ""); sub(/\).*/, ""); print "link=" $0 }'
# Only the first resolver: the others are for some domains.
/usr/sbin/scutil --dns | awk '
  /^resolver #2/ { exit }
  /nameserver\[/ { servers = servers (servers ? ", " : "") $3 }
  END { print "dns=" servers }'
# The page macOS itself uses: a network that asks to sign in answers another one.
if /usr/bin/curl -s -m 3 http://captive.apple.com/hotspot-detect.html | grep -q Success; then
  echo "internet=yes"
fi
