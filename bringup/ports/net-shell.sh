#!/bin/bash
# Net Shell — run from the Ports menu on the handheld.
#
# Starts an SSH server (key login only, no passwords) so the handheld can be
# reached over a wired network adapter plugged into its OTG port.
# Installs to /storage/netshell. Does not start itself at boot.

. /etc/profile 2>/dev/null

SRC=/storage/roms/ports_scripts/netshell
OUT=/storage/roms/ports_scripts/net-shell-report
DST=/storage/netshell
mkdir -p "$OUT" "$DST"
exec >"$OUT/net-shell.log" 2>&1
set -x
date

# SSH server and its libraries (the games partition cannot hold executables)
cp -f "$SRC"/bin/* "$DST"/
chmod 755 "$DST"/*
RUN="$DST/ld-musl-aarch64.so.1 --library-path $DST"

# authorised keys
chmod go-w /storage
mkdir -p /storage/.ssh
cp -f "$SRC/authorized_keys" /storage/.ssh/authorized_keys
chown -R root:root /storage/.ssh
chmod 700 /storage/.ssh
chmod 600 /storage/.ssh/authorized_keys

# host key, created once
[ -s "$DST/hostkey" ] || $RUN "$DST/dropbearkey" -t ed25519 -f "$DST/hostkey"

# server: -s no password logins, -F foreground, -E log to stderr
systemctl stop netshell 2>/dev/null
systemctl reset-failed netshell 2>/dev/null
systemd-run --unit=netshell $RUN "$DST/dropbear" -F -E -s -p 22 -r "$DST/hostkey" ||
  (setsid nohup $RUN "$DST/dropbear" -F -E -s -p 22 -r "$DST/hostkey" >"$OUT/dropbear.log" 2>&1 &)
sleep 2
systemctl status netshell --no-pager

# wired network: make sure it is switched on, then wait for an address
connmanctl enable ethernet
for i in $(seq 1 30); do
  ip -4 addr show scope global | grep -q inet && break
  sleep 2
done
ip addr
ip route
connmanctl technologies
connmanctl services
lsusb
dmesg | tail -n 80 >"$OUT/dmesg-tail.txt"
journalctl -u netshell --no-pager 2>/dev/null | tail -n 20
netstat -ltn 2>/dev/null || ss -ltn
date
sync
