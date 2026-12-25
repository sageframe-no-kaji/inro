# Inro: state memory

Where the build stands. Updated in place at every pause.

**STATE-SUMMARY**
- **COMPLETED** — 2026-12-25: first target handheld backed up, profiled, and brought up to a root
  shell over wifi on its stock firmware, surviving reboot; repository created; device profile,
  bring-up record and pre-seed notes written.
- **NEXT** — Test whether a community games firmware (dArkOS first) boots on the first target, using
  the spare 16 GB card; then write the seed (Kamae 1) from `ho-process/pre-seed-notes.md`.
- **ACTION ITEMS / BLOCKS** — Andrew to confirm the name Inro; Andrew to decide when the repository
  goes public; Music Assistant to be trialled against the HomePods before the design relies on it;
  the handheld's model name is unconfirmed.
- **PROJECT LIFECYCLE** — `kamae`

## Working memory

- The handheld runs the seller's EmuELEC 4.7 with three additions on its settings partition: a wifi
  driver, an SSH server and two boot services. See `docs/bring-up.md`.
- Machine-local facts (the handheld's address, which keys log in, where the card backup sits) are in
  `local/local-notes.md`, which is not committed.
- No project scaffold exists yet: no verification stack, no agent instructions file. That comes after
  the Kamae documents, through the project-environment setup.
