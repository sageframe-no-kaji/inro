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
