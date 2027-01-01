#!/bin/sh
# Print the DNS servers configured on the Wi-Fi network service on one line.
networksetup -getdnsservers Wi-Fi | awk 'NR == 1 { out = $0; next } { out = out ", " $0 } END { print out }'
