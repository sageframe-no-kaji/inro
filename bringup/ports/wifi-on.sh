#!/bin/bash
# WiFi On — run from the Ports menu on the handheld, with the dongle plugged in.
#
# Loads the Realtek RTL8188EU driver (built for this kernel, not part of the
# seller's firmware), switches wifi on, and starts the SSH server.
# After it finishes, join a network from Start -> Network Settings.
# Nothing here survives a reboot except the files copied to /storage/netshell.

. /etc/profile 2>/dev/null

SRC=/storage/roms/ports_scripts/netshell
OUT=/storage/roms/ports_scripts/wifi-on-report
DST=/storage/netshell
mkdir -p "$OUT" "$DST"
exec >"$OUT/wifi-on.log" 2>&1
set -x
date
uname -r
lsusb

cp -f "$SRC/8188eu.ko" "$DST/8188eu.ko"
dmesg -c >/dev/null
if ! lsmod | grep -q '^8188eu'; then
  insmod "$DST/8188eu.ko"
  echo "insmod exit code: $?"
fi
# wait for the wifi interface to appear (the dongle may be plugged in late)
for i in $(seq 1 45); do
  ls /sys/class/net | grep -qE '^wl' && break
  sleep 2
done
lsmod
lsusb
dmesg >"$OUT/dmesg-driver.txt"
ls /sys/class/net
ip link
systemctl is-active connman wpa_supplicant

rfkill unblock all
connmanctl enable wifi
sleep 3
connmanctl scan wifi
sleep 6
connmanctl technologies
connmanctl services
dmesg >"$OUT/dmesg-after-scan.txt"
date
sync

# SSH server, so the handheld is reachable once it has joined a network
bash /storage/roms/ports_scripts/net-shell.sh
