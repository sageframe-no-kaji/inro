#!/bin/bash
# usage: rtc-sleep.sh SECONDS  -- suspend now, wake by the clock chip after SECONDS
echo 0 > /sys/class/rtc/rtc0/wakealarm
echo $(( $(date +%s) + $1 )) > /sys/class/rtc/rtc0/wakealarm
echo "ROUND rtc_alarm_in=$1 set_at=$(date +%s.%N) $(date +%T)" >> /home/ark/trial/sleep.log
sync; systemctl suspend
