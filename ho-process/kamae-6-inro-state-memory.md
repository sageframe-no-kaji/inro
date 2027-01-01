# Inro: state memory

Where the build stands. Updated in place at every pause.

**STATE-SUMMARY**
- **COMPLETED** — 2026-12-26: three trials on the first target, recorded in
  `docs/audio-and-sleep-trials.md` (pull request 3, open). AirPlay from the handheld to a HomePod
  works with `cliraop`; the board suspends and wakes; ROCKNIX's mainline 7.1.2 kernel drives the
  board (screen, buttons, unpatched wifi, suspend, a game), with the speaker working after its
  overlay was regenerated with `SRs`. The wifi dongle's dropouts were traced to its adapter joint.
  A second landscape search found recent projects that overlap parts of Inro. 2026-12-27: case
  opened and the board photographed; serial console pads found.
- **NEXT** — Decide the base at the top of the System Design (Kamae 2): a Debian image on ROCKNIX's
  kernel and board files, or Inro installed onto ROCKNIX. Before that, the Music Assistant trial.
- **ACTION ITEMS / BLOCKS** — pull request 3 awaits review and merge; the seed is overtaken on
  three points the System Design must settle (kernel, launch scope, landscape); Music Assistant
  trial needs an API token placed outside the chat; internal wifi is wanted and needs solder
  points found on the board; thirty-minute AirPlay hold, stereo pair and battery cost asleep are
  unmeasured; ROCKNIX's overlay generator picks the wrong speaker wiring for this board (worth
  reporting upstream); Inro is not yet in keisaku's manifest.
- **PROJECT LIFECYCLE** — `kamae`

## Working memory

### Where things are

- **Documents.** The seed is `ho-process/kamae-1-inro-seed.md` (accepted 2026-12-26). The device is
  described in `docs/device-profile.md`. Firmware tests are in `docs/base-firmware-test.md` and
  `docs/audio-and-sleep-trials.md`. `metadata/description.md` is the catalogue description.
- **Machine-local facts** (addresses, logins, host keys, where images and backups sit) are in
  `local/local-notes.md`, which is not committed.
- **No project scaffold exists yet**: no verification stack, no agent instructions file. That comes
  after the Kamae documents, through the project-environment setup.

### The handheld as it stands

- Two cards. The original 64 GB card runs the seller's EmuELEC 4.7 with three additions on its
  settings partition; see `docs/bring-up.md`. It is backed up and has not been touched since.
- The spare 16 GB card runs ROCKNIX `20261201-b`, having run ArkOS and then dArkOS. Its overlay was
  regenerated with the `SRs` option; the automatic one is kept beside it as `mipi-panel.dtbo.auto`.
  An audiobook chapter and one open-source game were put on it for testing.
- The dArkOS system is gone from the card. Its wifi patch and the trial scripts are in
  `bringup/darkos/`; its logs, board files and the patched program are in the uncommitted
  `local/work/darkos-trial/`.
- The case has been opened. The board carries a four-pad row labelled `VCC TX RX GND` and a
  three-hole header labelled `GND RX TX`. No wifi module footprint was seen. Whether the two sets
  of serial pads are one port or two has not been checked with a meter.

### Decisions waiting for the System Design

1. **The base.** ROCKNIX already does cross-board support: one image, a generic device tree for
   clones, and an overlay generated from each unit's stock device tree. Either build a Debian image
   on its kernel and board files, or install Inro onto ROCKNIX and maintain no base. The second
   gives up Debian packages and the image-building the seed wants to learn.
2. **The kernel.** The seed names the vendor's 5.10 kernel. Mainline 7.1 works on this board and
   removes the wifi patch. Andrew has said he wants a modern kernel and a cross-board build.
3. **Launch scope.** On 2026-12-26 Andrew said he wants both audio routes (AirPlay from the handheld
   and Music Assistant), Audiobookshelf, Home Assistant, cameras and an emulator at launch. The
   seed requires one audio route and puts Games after the first version.
4. **The landscape.** Gamepad-driven Home Assistant clients and lean systems for this chip family
   now exist as prototypes. Nothing found sends sound to AirPlay speakers from a handheld or puts
   lights, cameras and audiobooks behind one launcher. The seed's landscape section is overtaken;
   the seed is accepted and stays as written.

### Hardware questions open

- **Internal wifi.** Wanted, because the external dongle drops off USB when the unit is handled
  (about sixty times in twenty-two minutes of use; none in ten minutes lying still). The route is
  a USB wifi module wired inside the case. The chip has no PCIe, so a mini-PC wifi card will not
  serve. Solder points for the data port's four lines are to be found with a meter; whether the
  second USB controller's lines reach pads is unknown.
- **Unexplained.** The unit went down by itself once on dArkOS, and once would not start with the
  charger connected. Two freezes under ArkOS. No microphone found.
