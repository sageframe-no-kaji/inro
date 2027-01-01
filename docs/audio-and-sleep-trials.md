# Audio and sleep trials: AirPlay and suspend on the first target

Two questions the seed left open, tried on 2026-12-26 on the dArkOS test card described in `docs/base-firmware-test.md`: whether the handheld can send its own sound to a HomePod over AirPlay, and whether the board sleeps and wakes.

A third trial was added on the day: a modern kernel on this board, by way of ROCKNIX.

All three work. AirPlay plays from the handheld to a HomePod, and the thirty-minute hold failed for a reason outside AirPlay: the wifi dongle fell off the USB bus. The board suspends and wakes every time it was asked, with the screen back about two seconds after the wake signal. A mainline 7.1 kernel starts on the board with screen, buttons, wifi and suspend working, and sound after one correction.

## Getting onto the trusted network

AirPlay finds speakers by local-network discovery, and the HomePods are on the trusted wifi. The handheld was on the IoT wifi because dArkOS could not join the trusted one, so that had to be fixed first.

The cause is not the passphrase and not WPA3 as such. The log line is:

```
WPA: RSNXE mismatch between Beacon/ProbeResp and EAPOL-Key msg 3/4
```

- The access point offers WPA2 and WPA3 together, and announces a WPA3 capability field (the RSNXE) in its beacons.
- The `r8188eu` driver on the 4.4 kernel is an old type with no modern wifi interface to the kernel (`/sys/class/ieee80211` is empty). It leaves that field out of its scan results.
- The access point repeats the field in the third message of the key exchange. `wpa_supplicant` 2.10 sees a field that the scan did not show, treats it as a possible downgrade attack, and disconnects.
- No connection setting turns the check off. A profile forced to WPA2 with protected management frames disabled fails the same way.

The fix is a one-line patch to Debian's `wpa_supplicant` 2.10-24, in `bringup/darkos/rsnxe-absent-in-scan.patch`. It removes one clause of the check: the case where the scan showed no field and the access point then sends one. The other mismatch cases are still rejected. The unit cannot do WPA3, so it loses no protection it had.

| Step | Detail |
|---|---|
| Build | On the handheld, from `apt-get source wpa`, with Debian's own build configuration; 7 minutes on three cores |
| Install | Replaces `/usr/sbin/wpa_supplicant`; the shipped file is kept beside it as `wpa_supplicant.darkos-original`; the `wpasupplicant` package is put on hold |
| Profile | A NetworkManager profile with `key-mgmt=wpa-psk` and `pmf=1`, priority above the IoT profile, which stays as a fallback |
| Result | Joins the mixed WPA2/WPA3 network on the first attempt, and again by itself after every restart and every wake |

ArkOS joined the same network without a patch. Ubuntu 19.10 carries `wpa_supplicant` 2.9, which predates the check; the version on the ArkOS card was not read before the card was rewritten.

## Trial 1: AirPlay from the handheld

### Discovery

From the handheld on the trusted wifi, a discovery query for AirPlay speakers was answered by ten receivers: every HomePod in the house, an Apple TV and two Macs. The HomePods advertise no password and need no pairing; the Apple TV and the Macs require pairing. No router or HomePod setting was changed.

### Senders compared

| Sender | What it is | On this unit |
|---|---|---|
| `cliraop` (libraop) | One program that takes raw sound on its input and sends it to one speaker | Ready-built for this processor in the project's repository, 5 MB, MIT. Used for the trial |
| `pyatv` 0.18.0 | Python library and command-line tool: discovery, pairing, streaming | Installs with `pip` into a private folder in 2 minutes, 60 MB, MIT. Its scan found every speaker in 9 seconds. Playing through it was not tried |
| OwnTone | A music-server daemon with AirPlay 2 | Not packaged in Debian 13. Not tried |
| PipeWire 1.4.2 | Makes a speaker a system sound output | Packaged, but the unit runs neither PipeWire nor PulseAudio, so it would replace how all sound works. Not tried |
| PulseAudio | The older equivalent | Not tried |

AirPlay itself is Apple's and has no published specification for outside senders. Every sender here works from reverse engineering, and an Apple software update can break any of them. The HomePods were on tvOS 27.3.

### Results

The test material was a LibriVox audiobook in MP3, decoded on the handheld by the `ffmpeg` already in dArkOS and piped to `cliraop`, as `bringup/darkos/hold.sh` does.

| Check | Result |
|---|---|
| Ten-second tone to a HomePod mini | Connected and played, by the sender's log |
| Audiobook to an original HomePod | Heard in the room |
| Stereo pair | Sound came from one HomePod of the pair. The sender addresses single speakers; its option for starting several in step was not tried |
| Cost on the handheld | About 6% of one core for decoding and 6% for the sender; 390 MB of memory free throughout |
| Battery while streaming, screen on | About 0.55 A, roughly five hours from the 2,832 mAh battery |
| Retransmissions | The HomePod asked for 693 packets again in ten minutes, most of them while `pip` was installing `pyatv` on the same unit. Wifi signal read 6 to 14 out of 100 for most of the run |
| Thirty-minute hold | Failed at ten and a half minutes |

### Why the hold failed

The wifi dongle dropped off the USB bus four times in one hour (12:11, 12:15, 12:47 and 12:49). Each time the kernel logs a burst of transfer errors from the USB controller (`dwc2`) and then a disconnect. Three times it was detected again within a second; once it needed replugging by hand.

- The drop at 12:47 ended the stream. The unit rejoined the network three seconds later, but the HomePod had stopped listening.
- `cliraop` did not notice. It went on reporting playback into a dead connection for five more minutes.
- After the next drop the unit joined the IoT wifi instead of the trusted one, although the trusted profile has priority.

A child was sitting on or near the handheld during this period, and the dongle hangs off an adapter on the data port, so a knocked joint is the likely cause. That has not been separated from a fault that happens with the unit left alone.

### Still open

- The thirty-minute hold, repeated with the unit lying untouched.
- Whether both HomePods of a stereo pair can be driven.
- Playing through `pyatv`.
- A sender that detects a dead stream and reconnects.

## Trial 2: sleep and wake

### How dArkOS sleeps

- The kernel offers `freeze`, `mem` and `disk`. A press of the power button runs `/usr/local/bin/pause.sh`, which calls `systemctl suspend`.
- Wake sources enabled: the buttons, the power chip (charger, battery, clock) and the dongle's USB interface.
- dArkOS's sleep hook blanks the screen, then unloads the USB controller's driver before sleep and reloads it after. Its own comment calls this a workaround "until dwc2 is fixed". So the dongle is detected afresh on every wake.

### Results

Each round put the unit to sleep over SSH and woke it about 38 seconds later with the clock chip's alarm, using `bringup/darkos/rtc-sleep.sh`. Times come from a logger installed as a sleep hook (`bringup/darkos/sleep-hook.sh` and `wake-watch.sh`) and from the kernel log.

| Round | Kernel resume | Wifi back with an address, after resume | Network rejoined |
|---|---|---|---|
| 1 | 1.92 s | 5.1 s | trusted |
| 2 | 1.92 s | 10.2 s | trusted |
| 3 | 1.92 s | 8.0 s | trusted |
| 4 | 1.94 s | 7.0 s | trusted |
| 5 | 1.92 s | 5.5 s | trusted |

| Check | Result |
|---|---|
| Suspends and resumes | Five of five |
| Screen | The backlight is restored as the 1.9-second resume ends |
| Wifi after wake | Returns by itself, 5 to 10 seconds after resume. The dongle is detected within a second; joining the network takes the rest |
| Wake from a button press | Works: one sleep of 21 minutes 40 seconds was ended by the power button. Time to a usable menu was not timed by eye, and the logger's wifi timing for that wake is missing; the unit was on the trusted network when checked five minutes later |
| Battery cost asleep | Not established. The planned hour was cut short at 21 minutes 40 seconds, over which the gauge fell from 100% to 99% |

The battery gauge reports a percentage and a voltage but no charge counter, so a sleep can only be measured to the nearest 1% (28 mAh). One step in 21 minutes 40 seconds puts no useful bound on the drain; the seed's "still usable days later" needs a sleep of several hours to test.

## Other things seen

- **The unit went down by itself once.** It stopped answering between 13:22 and about 13:40 while charging and idle, and was found seven hours later not running. It had not suspended: the sleep logger recorded nothing. dArkOS keeps no log across restarts, so the cause is not known.
- **It would not start with the charger connected.** A few lines appeared on the screen and then nothing. With the charger unplugged it started normally. Seen once; not investigated.
- **Wifi is unsteady at start-up.** In the first minute after a boot the unit associated three times, with the driver refusing each association request before one succeeded.

## A modern kernel on the first target: ROCKNIX

The landscape search turned up projects running a mainline kernel on this chip family, both taking their kernel from ROCKNIX. ROCKNIX's own image was booted on the handheld on 2026-12-26 to see whether a modern kernel drives this board. It does. ROCKNIX is a games firmware in a sealed read-only image, so this was a test of its kernel and board files, not a choice of base.

### What was tested

| Item | Value |
|---|---|
| Image | `ROCKNIX-RK3326.aarch64-20261201-b.img.gz`, release `20261202` of `ROCKNIX/distribution` |
| Image SHA-256 | `9193c4f70806aafbb3d45e4904f4fc2bd6cc01bb7c51427eb58da877efa77892` |
| Card | The same spare 16 GB card, rewritten. The dArkOS system is gone; its board files, configuration, logs and the patched `wpa_supplicant` were copied off first |
| Board information | The unit's stock device tree (`docs/stock-firmware-report/live.dtb`) copied to the card's `stock/` folder as `rf3536k4ka.dtb`, with the second card slot left empty |

On first start ROCKNIX restarted itself while it configured the board. Its start-up script chose the generic clone device tree (`rk3326-gameconsole-eeclone.dtb`) and generated an overlay, `overlays/mipi-panel.dtbo`, from the stock device tree with `/usr/libexec/generic-dsi/rocknix_dtbo.py`.

### Results

| Check | Result |
|---|---|
| Kernel | 7.1.2 |
| Screen and buttons | Work with no hand-editing |
| Wifi with the RTL8188EU dongle | Driver `rtl8xxxu`, the modern type. Joined the mixed WPA2/WPA3 network with no patch. Signal read 70 out of 100 |
| Suspend and wake | One round, woken by the clock alarm: works. Wifi was associated again about 1.7 seconds after resume |
| Battery gauge | Reports a charge counter, so drain can be measured properly on this kernel |
| Memory visible | 730 MB |
| Graphics | ARM's closed Mali kernel driver, loaded as an out-of-tree module |
| Speaker | Silent as generated; works after the fix below |
| Headphones | Work |
| Tailscale, Syncthing | Included in the image |
| A game through the emulators | Not yet confirmed |

### Speaker fix

The generated overlay enabled the device tree's "amplified" sound card, which feeds the speaker from the sound chip's headphone output through a separate amplifier. The generator picks that whenever the stock device tree gives the codec a `spk-ctl-gpios` line. This board has that line and no such amplifier: its speaker runs off the chip's own speaker output, the same fact that kept ArkOS and dArkOS silent.

A listening test settled it. With the mixer's `Playback Mux` set to `SPK`, a tone was heard from the speaker whether the enable line was high or low. With the mux at `HP`, the system's own choice, nothing was heard.

The generator has an option for this, `SRs`, which forces the "simple" sound card:

```
/usr/libexec/generic-dsi/rocknix_dtbo.py /flash/stock/rf3536k4ka.dtb SRs -o /flash/overlays/mipi-panel.dtbo
```

run with `/flash` remounted read-write. The automatically generated file is kept beside it as `mipi-panel.dtbo.auto`. After a restart the simple card is the active one. The generator's rule is wrong for this board and is worth reporting to ROCKNIX.

### The dongle drops here too

The kernel log shows the same burst of `dwc2` transfer errors followed by a USB disconnect as on dArkOS, far more often: the dongle was detected afresh about sixty times in twenty-two minutes of use, in clusters that matched the unit being picked up or headphones being plugged in. It recovers by itself within a second or two each time, where dArkOS sometimes needed a replug, but SSH sessions were cut repeatedly. The modern kernel does not cure it, so the cause is the dongle, its adapter or the port, not the 4.4 kernel.

A ten-minute watch with the unit lying flat and untouched recorded no drops at all: five minutes idle, then five with a download started on the unit (the transfer itself was not checked). Against roughly sixty re-detections in twenty-two minutes of handling, that points at the physical connection: the dongle sits on a C-to-A adapter in the data port and the joint loses contact when the unit is moved. The port's supply read a steady 4.9 V setting throughout; that figure is the regulator's setting, not a measurement.

## What carries over to another kernel

dArkOS runs kernel 4.4. The lean image is meant to use another kernel, so:

| Result | Carries over | Why |
|---|---|---|
| AirPlay discovery, the senders, the HomePods needing no pairing | Yes | Ordinary programs on the same Debian 13 |
| Processor and memory cost of streaming | Yes | Same processor, same programs |
| The `wpa_supplicant` patch | Only where the wifi driver is the old type | A driver with the modern kernel interface reports the field and needs no patch |
| That the board can suspend and wake at all | Needs repeating | Suspend depends on the kernel, the boot loader and the board file |
| Resume time, wifi return time, battery cost asleep | Needs repeating | Same reason; the USB reload workaround is dArkOS's own |
| The dongle dropping off the bus | Needs repeating | Partly mechanical, partly the 4.4 kernel's USB controller driver |

## Landscape, looked at again

The seed's search on 2026-12-25 found no gamepad-driven Home Assistant client for this class of handheld. A wider search on 2026-12-26 found several projects, all begun in the previous six weeks. None was run.

| Project | What it is |
|---|---|
| `atilcelik/r36s-homeassistant-panel` | Starts an R36S on ArkOS into a Home Assistant panel. Python and SDL2, MIT, one commit |
| `marek-nereca/hhha` | Home Assistant tiles and a full-screen camera view for the TrimUI Brick. Rust and SDL2, MIT |
| `ruderigo/RK3326_Linux` | Minimal Debian 13 on the boot files and 5.10 kernel of `arkos4clone`, with boot files for every board that project supports on one card. Tested on an R36 Max, which has this unit's panel. MIT |
| `IFAKA/r36s-lean` | A slimmed dArkOS on a mainline 7.1 kernel with ROCKNIX's patches, for one 640×480 panel. Includes a script that builds a mainline board file from a unit's stock one. MIT |
| `nzeuslab/nzeus-deck` | Debian 12 on a mainline 7.2 kernel as a pocket computer, for one RK3326 board. GPL-3.0 |
| `ExpandedPlum/ABS-NextUi`, `juanvillacortac/audiofilus` | An Audiobookshelf client for the TrimUI; a music and audiobook player for ArkOS-family handhelds |

Nothing was found that sends sound from a handheld to AirPlay speakers, drives Music Assistant from one, or puts lights, cameras and audiobooks behind one launcher.

## What this means for the design

- The seed's preferred audio route is real: a Linux sender on this unit plays to a HomePod, cheaply. Whether it holds for a whole book is not yet shown.
- The weak part of that route is the external wifi dongle, not AirPlay. A unit that must stay awake and connected for an hour on a bed needs wifi that survives being handled.
- Sending to a stereo pair needs more than the simplest sender gives.
- The three-second wake in the seed's success criteria is within reach on this board. Network-dependent tiles will lag the screen by several seconds unless the USB reload can be dropped.
- Minimal Debian 13 on the 5.10 kernel, the pairing the seed calls unproven, has been run by someone else on a board with the same panel.
- A mainline kernel drives this board: screen, buttons, sound, wifi and suspend all work under ROCKNIX's 7.1.2 with one sound correction. The seed's choice of the vendor 5.10 kernel should be reopened in the System Design.
- ROCKNIX already does the cross-board work: one image, a generic device tree for clones, and an overlay generated from each unit's stock device tree. Two ways to use it are open: a Debian image built on its kernel and board files, or Inro installed onto ROCKNIX itself.
- The wifi dongle falls off the bus when the unit is handled, on both kernels, and not when it lies still. For a remote that is picked up constantly this is the main hardware risk. A sturdier fitting is the short answer and internal wifi the long one.
- The landscape section of the seed is overtaken. Inro's distinct parts are sound to the HomePods and the launcher that holds the tiles together.
