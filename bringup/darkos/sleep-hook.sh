#!/bin/bash
# Inro trial logger: records suspend and resume times, battery, and wifi return.
L=/home/ark/trial/sleep.log
b() { B=/sys/class/power_supply/battery; echo "cap=$(cat $B/capacity) uv=$(cat $B/voltage_now) ua=$(cat $B/current_now) status=$(cat $B/status)"; }
case $1 in
  pre)  echo "PRE  $(date +%s.%N) $(date +%T) up=$(cut -d' ' -f1 /proc/uptime) net=$(nmcli -t -f GENERAL.CONNECTION dev show wlan0 2>/dev/null | cut -d: -f2) $(b)" >> $L; sync ;;
  post) echo "POST $(date +%s.%N) $(date +%T) up=$(cut -d' ' -f1 /proc/uptime) $(b)" >> $L
        systemd-run --unit=inro-wake-watch-$(date +%s) --collect /home/ark/trial/wake-watch.sh >/dev/null 2>&1 ;;
esac
