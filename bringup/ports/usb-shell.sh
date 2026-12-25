#!/bin/bash
# USB Shell — run from the Ports menu on the handheld.
#
# 1. Writes a hardware/software report to the games partition (readable on a Mac).
# 2. Turns the OTG port into a USB serial device and puts a root shell on it,
#    so a computer on the other end of the cable gets a console.
#
# Nothing here is permanent: it all disappears on reboot.

. /etc/profile 2>/dev/null

OUT=/storage/roms/ports_scripts/usb-shell-report
mkdir -p "$OUT"
LOG="$OUT/usb-shell.log"
exec >"$LOG" 2>&1
set -x

date
uname -a
cat /proc/cmdline
tr -d '\0' </proc/device-tree/model; echo
tr '\0' '\n' </proc/device-tree/compatible

# ---- report: everything needed to build software for this board ----
zcat /proc/config.gz >"$OUT/kernel-config.txt" 2>&1
dmesg >"$OUT/dmesg.txt" 2>&1
lsmod >"$OUT/lsmod.txt" 2>&1
lsusb >"$OUT/lsusb.txt" 2>&1
cat /proc/cpuinfo >"$OUT/cpuinfo.txt" 2>&1
cat /proc/meminfo >"$OUT/meminfo.txt" 2>&1
cat /proc/partitions >"$OUT/partitions.txt" 2>&1
mount >"$OUT/mount.txt" 2>&1
df -h >"$OUT/df.txt" 2>&1
ip addr >"$OUT/ip-addr.txt" 2>&1
ps >"$OUT/ps.txt" 2>&1
cat /proc/bus/input/devices >"$OUT/input-devices.txt" 2>&1
cat /sys/kernel/debug/gpio >"$OUT/gpio.txt" 2>&1
cat /sys/kernel/debug/pinctrl/*/pinmux-pins >"$OUT/pinmux.txt" 2>&1
cat /sys/class/drm/*/modes >"$OUT/drm-modes.txt" 2>&1
ls -la /sys/class/net /sys/class/udc /sys/bus/usb/devices /sys/class/power_supply /dev/tty* >"$OUT/sysfs-listing.txt" 2>&1
systemctl list-units --no-pager >"$OUT/systemd-units.txt" 2>&1
cp /storage/.config/emuelec/configs/emuelec.conf "$OUT/emuelec.conf" 2>&1
# live copy of the device tree, exactly as the running kernel sees it
[ -r /sys/firmware/fdt ] && cp /sys/firmware/fdt "$OUT/live.dtb"

# ---- USB role: find every switch the kernel offers and note its state ----
find /sys/devices /sys/kernel/debug/usb -maxdepth 6 \( -name otg_mode -o -name dr_mode -o -name mode -o -name role \) 2>/dev/null |
  grep -iE 'usb|otg|phy' | while read -r f; do echo "$f = $(cat "$f" 2>&1)"; done

for f in $(find /sys/devices -maxdepth 6 -name otg_mode 2>/dev/null); do
  echo peripheral >"$f"
  echo "after write: $f = $(cat "$f" 2>&1)"
done

# ---- USB gadget: one serial port ----
mountpoint -q /sys/kernel/config || mount -t configfs none /sys/kernel/config
G=/sys/kernel/config/usb_gadget/shell
if [ ! -d "$G" ]; then
  mkdir -p "$G"
  echo 0x1d6b >"$G/idVendor"  # Linux Foundation
  echo 0x0104 >"$G/idProduct" # multifunction composite gadget
  mkdir -p "$G/strings/0x409"
  echo handheld0001 >"$G/strings/0x409/serialnumber"
  echo Handheld >"$G/strings/0x409/manufacturer"
  echo "Handheld USB Shell" >"$G/strings/0x409/product"
  mkdir -p "$G/configs/c.1/strings/0x409"
  echo serial >"$G/configs/c.1/strings/0x409/configuration"
  mkdir -p "$G/functions/acm.GS0"
  ln -s "$G/functions/acm.GS0" "$G/configs/c.1/"
fi
ls /sys/class/udc
UDC=$(ls /sys/class/udc | head -n1)
[ -n "$UDC" ] && [ -z "$(cat "$G/UDC")" ] && echo "$UDC" >"$G/UDC"
echo "UDC bound: $(cat "$G/UDC")"
sleep 2
ls -la /dev/ttyGS0

# ---- root shell on the serial port, detached so it outlives this script ----
cat >/tmp/usb-shell-loop.sh <<'EOS'
#!/bin/bash
. /etc/profile 2>/dev/null
export HOME=/storage TERM=vt100
while true; do
  if [ -c /dev/ttyGS0 ]; then
    if busybox getty --help >/dev/null 2>&1 || busybox --list 2>/dev/null | grep -qx getty; then
      busybox getty -n -l /usr/bin/bash -L 115200 ttyGS0 vt100
    else
      setsid /usr/bin/bash -i </dev/ttyGS0 >/dev/ttyGS0 2>&1
    fi
  fi
  sleep 1
done
EOS
chmod +x /tmp/usb-shell-loop.sh
systemctl stop usb-shell 2>/dev/null
systemd-run --unit=usb-shell /tmp/usb-shell-loop.sh ||
  (setsid nohup /tmp/usb-shell-loop.sh >/dev/null 2>&1 &)

sleep 3
dmesg | tail -n 60 >"$OUT/dmesg-after-gadget.txt"
systemctl status usb-shell --no-pager
date
sync
