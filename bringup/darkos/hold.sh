#!/bin/bash
cd /home/ark/trial
SPEAKER=${1:?usage: hold.sh SPEAKER_ADDRESS [MODEL] [VOLUME]}; MODEL=${2:-AudioAccessory5,1}; VOLUME=${3:-25}
echo "START $(date +%T) $(date +%s)" > hold.status
( while true; do
    echo "$(date +%T) load=$(cut -d' ' -f1 /proc/loadavg) memavail_mb=$(awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo) wifi=$(awk 'END{print $3,$4}' /proc/net/wireless) batt=$(cat /sys/class/power_supply/battery/capacity)% ma=$(( $(cat /sys/class/power_supply/battery/current_now)/1000 )) cpu_ffmpeg=$(ps -C ffmpeg -o %cpu= | head -1) cpu_cliraop=$(ps -C cliraop -o %cpu= | head -1) net=$(nmcli -t -f GENERAL.CONNECTION dev show wlan0 | cut -d: -f2)"
    sleep 60
  done ) > hold.stats 2>&1 &
STATS=$!
ffmpeg -loglevel error -f concat -i book.txt -t 2160 -f s16le -ar 44100 -ac 2 - 2> hold.ffmpeg.log | ./cliraop -p 7000 -v "$VOLUME" -a -t 0,3,5 -o "$MODEL" -d 3 "$SPEAKER" - > hold.cliraop.log 2>&1
echo "END $(date +%T) $(date +%s) ffmpeg=${PIPESTATUS[0]} cliraop=${PIPESTATUS[1]}" >> hold.status
kill $STATS
