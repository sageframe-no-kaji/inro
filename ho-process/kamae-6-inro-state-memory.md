# Inro: state memory

Where the build stands. Updated in place at every pause.

**STATE-SUMMARY**
- **COMPLETED** — 2026-12-26: first target handheld backed up, profiled, and brought up to a root
  shell over wifi on its stock firmware; repository created; ArkOS and dArkOS each proven to boot on
  the first target from a spare card with screen, buttons, wifi, SSH and speaker working; board
  identified as `R36S-V20 2025-05-18` with a 720×720 panel; seed (Kamae 1) drafted in full at
  `ho-process/kamae-1-inro-seed.md` after three rounds of conversation.
- **NEXT** — Andrew merges the `docs/seed` pull request, which accepts the seed; then try AirPlay
  from the handheld to a HomePod and measure sleep and wake, before the System Design (Kamae 2).
- **ACTION ITEMS / BLOCKS** — no microphone found on the unit (headset-in-jack test or opening the
  case would settle it); repository made public 2026-12-26; the seed is on branch `docs/seed`, pushed, with a pull request open; neither route to the HomePods (AirPlay from the handheld, Music Assistant through Home Assistant) has been tried; the board's sleep and wake are unmeasured; headphone output on dArkOS not re-tested since the speaker fix; the handheld is on the
  IoT wifi because dArkOS cannot join the WPA2/WPA3 trusted network, and it belongs on the trusted
  one; two undiagnosed freezes under ArkOS after
  something was plugged in.
- **PROJECT LIFECYCLE** — `kamae`

## Working memory

- Two cards exist for the handheld. The original 64 GB card runs the seller's EmuELEC 4.7 with three
  additions on its settings partition (wifi driver, SSH server, two boot services); see
  `docs/bring-up.md`. The spare 16 GB card now runs dArkOS, having run ArkOS first; see `docs/base-firmware-test.md`.
- Machine-local facts (the handheld's address, which keys log in, where the card backup sits) are in
  `local/local-notes.md`, which is not committed.
- No project scaffold exists yet: no verification stack, no agent instructions file. That comes after
  the Kamae documents, through the project-environment setup.
