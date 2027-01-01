#!/bin/sh
networksetup -getdnsservers Wi-Fi | awk 'NR == 1 { out = $0; next } { out = out ", " $0 } END { print out }'
