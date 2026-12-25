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
| Sound | Not confirmed. The mixer and codec are present; nobody has listened yet |
| Hot-plugging the dongle | The unit froze once when the dongle was plugged in while running. Not reproduced or diagnosed |

Observed on the running system:

- Ubuntu 19.10 underneath, with `apt` pointed at the old-releases archive. Python 3.7.5, gcc, git, mpv, ffmpeg and RetroArch are installed.
- Memory reported as 1.46 GB, against 0.98 GB under the stock firmware. The reason is not established.
- The system partition is 7.8 GB and 93% full as shipped: `/usr` 3.4 GB, `/home` 2.8 GB, `/opt` 0.7 GB.
- Mali-G31 graphics libraries and SDL2 are present.
- No kernel errors in the boot log.

## What this means for the design

- A base exists that already drives this hardware, so Inro does not need its own kernel or driver work on this device.
- The base is old. Ubuntu 19.10 left support in 2020, which limits what can be installed from packages and is a poor foundation to publish on. dArkOS, the Debian-based successor, lists the R36 Max as beta; it is the next thing to test.
- The base is not lean. Most of the 7.2 GB is emulators.
