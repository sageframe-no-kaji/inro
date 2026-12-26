#!/bin/bash
# Keep sound going to the right place on a board whose speaker is driven by the
# sound chip's own amplifier.
#
# ArkOS's R36 Max build assumes a separate amplifier chip and sets the playback
# route to SPK_HP, which on this board reaches the headphone jack only. Here the
# speaker needs the SPK route and headphones need HP, and nothing switches
# between them when headphones are plugged in. This loop does that, and puts the
# route back whenever something else resets it.
while true; do
  if amixer cget iface=CARD,name='Headphone Jack' 2>/dev/null | tail -n1 | grep -q 'values=on'; then want=HP; else want=SPK; fi
  have=$(amixer sget 'Playback Path' 2>/dev/null | sed -n "s/.*Item0: '\(.*\)'.*/\1/p")
  [ -n "$have" ] && [ "$have" != "$want" ] && amixer -q sset 'Playback Path' "$want"
  sleep 1
done
