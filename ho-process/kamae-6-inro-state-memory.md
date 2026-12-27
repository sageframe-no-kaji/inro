# Inro: state memory

Where the build stands. Updated in place at every pause.

**STATE-SUMMARY**
- **COMPLETED** — 2026-12-26: AirPlay from the handheld to a HomePod works with `cliraop` on dArkOS
  (heard by ear; the thirty-minute hold failed at ten minutes when the wifi dongle dropped off USB);
  dArkOS joins the WPA2/WPA3 trusted wifi with a one-line `wpa_supplicant` patch; the board suspends
  and wakes on dArkOS (five of five, 1.9 s resume, wifi back in 5 to 10 s); ROCKNIX's mainline 7.1.2
  kernel boots on the first target with screen, buttons, unpatched wifi and suspend working, and the
  speaker after regenerating its overlay with `SRs`; second landscape search done. All recorded in
  `docs/audio-and-sleep-trials.md`. Earlier: seed (Kamae 1) accepted; ArkOS and dArkOS each booted.
- **NEXT** — Try Music Assistant (running at the house, version 2.11.2) playing an Audiobookshelf
  book to a HomePod pair; then the System Design (Kamae 2), which must first choose the base: a
  Debian image on ROCKNIX's kernel and board files, or Inro installed onto ROCKNIX.
- **ACTION ITEMS / BLOCKS** — the seed is overtaken in three places the System Design must settle
  (vendor 5.10 kernel against mainline; both audio routes and Games now wanted at launch; the
  landscape gap has narrowed); the wifi dongle drops off USB when the unit is handled, on both
  kernels, and not at all in ten minutes lying untouched, so a sturdier fitting or internal wifi
  needs deciding; thirty-minute AirPlay hold, stereo
  pair and battery cost asleep are unmeasured; a game has not been confirmed running under ROCKNIX;
  ROCKNIX's overlay generator picks the wrong speaker wiring for this board (worth reporting
  upstream); the unit went down by itself once on dArkOS and would not start with the charger
  connected, both undiagnosed; no microphone found; two undiagnosed freezes under ArkOS.
- **PROJECT LIFECYCLE** — `kamae`

## Working memory

- Two cards exist for the handheld. The original 64 GB card runs the seller's EmuELEC 4.7 with three
  additions on its settings partition (wifi driver, SSH server, two boot services); see
  `docs/bring-up.md`. The spare 16 GB card now runs ROCKNIX, having run ArkOS and then dArkOS; see
  `docs/base-firmware-test.md` and `docs/audio-and-sleep-trials.md`. The dArkOS wifi patch and the
  trial scripts are in `bringup/darkos/`.
- Machine-local facts (the handheld's address, which keys log in, where the card backup sits) are in
  `local/local-notes.md`, which is not committed.
- No project scaffold exists yet: no verification stack, no agent instructions file. That comes after
  the Kamae documents, through the project-environment setup.
