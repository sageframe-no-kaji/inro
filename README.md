# Inro

A gamepad-driven home controller for cheap Linux handhelds.

Inro turns a pocket games console into a remote for the house: lights and speakers through Home Assistant, audiobooks from Audiobookshelf, a glance at the homelab, the cameras, and the games it was sold for. Each of those is a full-screen app behind a tile, and adding your own is meant to be as simple as adding a folder.

An inrō (印籠) is the small case worn hanging from the sash, made of stacked compartments, each holding something wanted within reach.

## Status

Early. There is no shell and no app yet. What exists:

- A first target device, brought up to the point of a root shell over wifi on its stock firmware.
- A written profile of that device and how the shell was obtained.
- Pre-seed notes: what the project is meant to be, and what is still undecided.

The project follows the [Ho System](https://github.com/sageframe-no-kaji/ho-system). Its next document is the seed.

## Where things are

| Path | Contents |
|---|---|
| `docs/device-profile.md` | The first target device: hardware, stock firmware, ports, quirks |
| `docs/bring-up.md` | How a shell was obtained on the stock firmware, and what did not work |
| `docs/base-firmware-test.md` | Whether a community firmware runs on the first target: ArkOS does |
| `docs/audio-and-sleep-trials.md` | AirPlay from the handheld, sleep and wake, and a mainline kernel by way of ROCKNIX |
| `docs/stock-firmware-report/` | Raw evidence read off the device: kernel configuration, boot log, device tree |
| `bringup/ports/` | Scripts run from the handheld's Ports menu to get the first shell |
| `bringup/device/` | The boot script and service definitions installed on the handheld |
| `bringup/wifi-driver/` | Build script for the wifi driver the stock firmware lacks |
| `bringup/arkos/` | Sound-routing service added to the ArkOS test card |
| `ho-process/` | Project process documents: pre-seed notes and the state memory |

`local/` is not in the repository. It holds card backups, firmware images, build trees and binaries on the machine doing the work.

## Licence

MIT. That covers the code and documents in this repository. Software Inro builds or runs alongside, such as kernel drivers, emulators and the base firmware, keeps its own licence.
