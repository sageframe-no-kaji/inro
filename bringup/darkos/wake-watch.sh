#!/bin/bash
L=/home/ark/trial/sleep.log; T0=$(date +%s.%N); usb=; link=; ip=; png=
el() { awk -v a=$(date +%s.%N) -v b=$T0 "BEGIN{printf \"%.1f\", a-b}"; }
for i in $(seq 1 600); do
  [ -z "$usb" ]  && [ -e /sys/class/net/wlan0 ] && usb=$(el)
  [ -z "$link" ] && [ "$(cat /sys/class/net/wlan0/operstate 2>/dev/null)" = up ] && link=$(el)
  [ -z "$ip" ]   && ip -4 addr show wlan0 2>/dev/null | grep -q "inet " && ip=$(el)
  if [ -n "$ip" ] && GW=$(ip route | awk "/^default/{print \$3; exit}"); [ -n "$GW" ] && ping -c1 -W1 "$GW" >/dev/null 2>&1; then png=$(el); break; fi
  sleep 0.2
done
echo "WIFI after_post_s: dongle=$usb link=$link address=$ip gateway_ping=$png net=$(nmcli -t -f GENERAL.CONNECTION dev show wlan0 2>/dev/null | cut -d: -f2) addr=$(ip -4 -br addr show wlan0 | awk '{print $3}')" >> $L
dmesg | grep -E "PM: suspend (entry|exit)|Suspending console|Restarting tasks|PM: resume of devices complete|wakeup|Wake" | tail -6 | sed 's/^/KERN /' >> $L
