#!/bin/bash
# Bring the USB wifi dongle up and get it onto the saved network.
#
# 1. Load the RTL8188EU driver (not part of the vendor firmware).
# 2. If no wifi interface appears, power-cycle the OTG port and try again:
#    a dongle left plugged in across a boot fails its first enumeration.
# 3. If the saved network has not connected by itself, ask for it again:
#    the access point can refuse a reconnect that comes too soon after a drop,
#    and the network manager does not retry on its own.
#
# "--cycle" forces one port power-cycle first (used for testing).
MODE="/sys/devices/platform/ff2c0000.syscon/ff2c0000.syscon:usb2-phy@100/otg_mode"
have_wlan() { ls /sys/class/net | grep -q '^wl'; }
online() { connmanctl state 2>/dev/null | grep -qE 'State = (ready|online)'; }
cycle() { echo peripheral >"$MODE"; sleep 3; echo otg >"$MODE"; sleep 4; }

echo "wifi-up start: $(date)"
lsmod | grep -q '^8188eu' || insmod /storage/netshell/8188eu.ko
[ "$1" = "--cycle" ] && { echo "forced port power-cycle"; cycle; }

for try in 1 2 3 4; do
  for i in 1 2 3 4 5 6; do have_wlan && break 2; sleep 1; done
  echo "no wifi interface; power-cycling the OTG port (attempt $try)"
  cycle
done
have_wlan || { echo "gave up: dongle not detected"; exit 0; }
echo "wifi interface present"

for try in $(seq 1 12); do
  for i in 1 2 3 4 5; do online && { echo "online (round $try)"; exit 0; }; sleep 1; done
  for svc in $(connmanctl services 2>/dev/null | grep -E '^\*' | awk '{print $NF}' | grep '^wifi_'); do
    echo "asking to connect (round $try)"
    timeout 20 connmanctl connect "$svc"
  done
done
online || echo "gave up: wifi interface is up but the network did not connect"
exit 0
