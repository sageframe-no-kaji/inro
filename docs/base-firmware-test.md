# Base firmware test: ArkOS on the first target

Whether a maintained community system runs on the first target device, tested on 2026-12-25 with a spare 16 GB card. The device is described in `docs/device-profile.md`.

It does. ArkOS boots, and the screen, buttons and wifi work without any change.

## What was tested

| Item | Value |
|---|---|
| Image | `ArkOS_R36Max_v2.0_08112025.img.xz` from the `AeolusUX/ArkOS-K36` releases (tag `ArkOS.K36.08112025`) |
| Image SHA-256 | `19cccf0b061015e6226a…` (full value beside the download in `local/firmware/`) |
| Why this build | The unit's `rf3536k4ka.dtb` file and `EMUELEC`/`EEROMS` partition names mark it as one of the "EmuELEC clone" family, which community sources tie to the K36, R36 Pro and R36 Max. The R36 Max has the same 720×720 screen. |

## How close the build is to the stock firmware

Compared before first boot, from the image's boot partition and the stock card backup:

- **Kernel.** `5.10.160-ge8de3988c23f-dirty`, built with the same toolchain as the stock `5.10.160-g3ee18cae74dc-dirty`. Same vendor kernel family, a different revision.
- **Device tree.** Same file name. Of 3,335 properties, 13 differ. The panel definition and timings are identical.
- **Differences.** Speaker volume; a `use-ext-amplifier` flag the stock file lacks; the BOOST regulator range (5.0 to 5.4 V against the stock 4.8 V); the stock file's built-in boot arguments are removed.

## Results

| Check | Result |
|---|---|
| Boots to the menu | Yes |
| Screen | Works, 720×720 |
| Buttons | Work in the menu |
| Wifi with the RTL8188EU dongle | Works with the dongle in at power-on; the driver is part of the build |
| SSH | Works after Options → Enable Remote Services; then enabled at boot by hand |
| Sound | Headphones work as shipped. The speaker is silent as shipped and works after two changes, described below |
| Hot-plugging | The unit froze twice, once after the wifi dongle was plugged in and once after headphones were. ArkOS keeps no logs across boots, so neither is diagnosed |
| Restart with the dongle in | Wifi did not come back after a software reboot until the dongle was replugged, the same enumeration fault seen on the stock firmware |

Observed on the running system:

- Ubuntu 19.10 underneath, with `apt` pointed at the old-releases archive. Python 3.7.5, gcc, git, mpv, ffmpeg and RetroArch are installed.
- Memory reported as 1.46 GB, against 0.98 GB under the stock firmware. The reason is not established.
- The system partition is 7.8 GB and 93% full as shipped: `/usr` 3.4 GB, `/home` 2.8 GB, `/opt` 0.7 GB.
- Mali-G31 graphics libraries and SDL2 are present.
- No kernel errors in the boot log.

## Speaker fix

This build is made for the R36 Max, which drives its speaker through a separate amplifier chip. The first target has none: its speaker runs off the sound chip's own amplifier. Two changes make the speaker work.

1. **Device tree.** In `/boot/rf3536k4ka.dtb`, the `use-ext-amplifier` property is removed from the codec node (`/i2c@ff180000/pmic@20/codec`) and `spk-volume` is set to the stock value, 6. The shipped file is kept beside it as `rf3536k4ka.dtb.arkos-original`.
2. **Playback route.** ArkOS sets the mixer's `Playback Path` to `SPK_HP` at boot, which on this board reaches the headphone jack only. The speaker needs `SPK` and headphones need `HP`. `bringup/arkos/audio-route.sh`, run by `bringup/arkos/audio-route.service`, picks the route from the headphone-jack state once a second and restores it when something else resets it.

Confirmed by ear on the speaker. Switching to headphones through the new service has not been listened to yet.

## What this means for the design

- A base exists that already drives this hardware, so Inro does not need its own kernel or driver work on this device.
- The base is old. Ubuntu 19.10 left support in 2020, which limits what can be installed from packages and is a poor foundation to publish on. dArkOS, the Debian-based successor, lists the R36 Max as beta; it is the next thing to test.
- The base is not lean. Most of the 7.2 GB is emulators.

# Base firmware test: dArkOS on the first target

The same test with dArkOS, the Debian-based successor to ArkOS, on 2026-12-25 and 26, using the same spare card. It also boots and works, with a different set of strengths.

## What was tested

| Item | Value |
|---|---|
| Image | `dArkOSRE_R36_trixie_04262026.7z`, the April 2026 beta of `southoz/dArkOSRE-R36`, from the project's beta-testing page |
| Archive SHA-1 | `9b5454b1a9ecb294bd8ca20c1fcd080e231586d1` (the project publishes no checksum for this beta) |
| Board files | The `dtb/clone/R36S-V12 2023-08-18 R36 MAX` folder, copied to the root of the boot partition as the project's instructions require |

## Which board files, and why

The board is printed `R36S-V20 2025-05-18`. dArkOS lists that board in three batches, all with a 640×480 screen. This unit has a 720×720 panel, a combination the project does not list.

The R36 Max entry was chosen by comparing the candidates with the handheld's stock device tree:

- Its panel setup sequence is byte-for-byte identical to the stock one (370 bytes).
- Its button wiring is identical to the V20 entries: all 17 button lines match.
- Its speaker-enable and headphone-detect lines (GPIO 103 and 86) are the ones the stock firmware uses.

## Results

| Check | Result |
|---|---|
| Boots to the menu | Yes. The project's own boot loader starts on this board |
| Screen and buttons | Work |
| Wifi with the RTL8188EU dongle | Driver present. Joins a WPA2 network. Fails on the WPA2/WPA3 mixed network with "secrets were required, but not provided" |
| Wifi after a software reboot | Comes back without replugging, unlike ArkOS and the stock firmware |
| SSH | Works after Options → Enable Remote Services; then enabled at boot by hand |
| Speaker | Silent as shipped; works after the fix below |
| Headphones | Work as shipped. Not re-tested after the speaker fix |

Observed on the running system: Debian 13, Python 3.13.5, kernel 4.4.189, 4.7 GB used on the system partition, and only 0.66 GB of memory visible, against 1.46 GB under ArkOS on the same board.

## Speaker fix

The same cause as on ArkOS. In `/boot/rk3326-r36s-linux.dtb` the `use-ext-amplifier` property is removed from the codec node and `spk-volume` set to 6; the shipped file is kept as `rk3326-r36s-linux.dtb.darkos-original`. In `/etc/r36_config.ini`, `alsa_path` is changed from `SPK_HP` to `SPK`; the original is kept as `r36_config.ini.darkos-original`. Changing the route alone, without the device tree edit, did not produce sound.

## ArkOS and dArkOS compared

| | ArkOS (R36 Max build) | dArkOS (R36 beta) |
|---|---|---|
| Underlying system | Ubuntu 19.10, out of support | Debian 13 |
| Python | 3.7 | 3.13 |
| Kernel | 5.10.160, the stock firmware's family | 4.4.189 |
| Boot loader | The vendor's, as on the stock card | The project's own |
| Memory visible | 1.46 GB | 0.66 GB |
| Joins a WPA2/WPA3 mixed network | Yes | No |
| Wifi returns after a software reboot | No | Yes |
| System partition in use | 7.2 GB | 4.7 GB |

Each has one half of what a lean base needs: ArkOS the kernel and boot loader, dArkOS the userland. Both halves are proven on this board, separately.
