# Device profile

The first Inro target: a cheap Linux handheld bought as a "Pro Max open source console". Everything here was read off the unit or its system card on 2026-12-25. Raw evidence is in `docs/stock-firmware-report/`.

## Identity

The circuit board is printed `R36S-V20 2025-05-18`, a known R36S-family clone board. Community firmware projects list that board only with a 640×480 screen; this unit carries the 720×720 panel of the R36 Max, a combination none of them lists. It was sold as a "Pro Max open source console" under a generic listing that is no longer online.

The stock card's `rf3536k4ka.dtb` file and its `EMUELEC` and `EEROMS` partition names mark it as one of the "EmuELEC clone" family, alongside the K36, R36 Pro and R36 Max.

What the unit says about itself:

| Property | Value |
|---|---|
| Board model string | `Rockchip rk3326 evb lpddr3 v12 board for linux` |
| Compatible | `rockchip,rk3326-evb-lp3-v12-linux`, `rockchip,rk3326` |
| Chip | Rockchip RK3326, newer "S" revision (`px30s` tables in the device tree) |
| CPU | 4 × Cortex-A35 |
| Memory | 1 GB |
| Graphics | Mali-G31 |
| Screen | 720×720, DSI panel, no touch |
| Power and sound | RK817 (charger, battery gauge, audio codec, headphone jack) |
| Storage | microSD only; no internal storage is visible to the kernel |
| Factory names | hostname `RuiSuo`; vendor drivers prefixed `zed` |
| Device tree file | `rf3536k4ka.dtb` |

Inputs, as the kernel names them: `play_joystick` (the gamepad), `adc-keys`, `zed_keyboard`, `rk805 pwrkey`, `headset-keys`.

## Ports

The unit has two USB-C sockets.

- **Charge port.** Announces itself correctly over a USB-C-to-C cable. Carries no data.
- **Data (OTG) port.** One DWC2 controller at `ff300000.usb`, switchable between host and device. It does not announce itself over a USB-C-to-C cable, so a computer sees nothing on that cable type. In host mode it powers and runs a dongle plugged in through a C-to-A adapter.

The device tree also declares a second USB host controller pair (`ff340000`, `ff350000`) and an SDIO wifi slot with a Bluetooth wake line. Whether either is wired to anything on this board is unknown until the case is opened.

## Stock firmware

A seller-modified EmuELEC 4.7 (`4.7-Nexus_nightly_20260309`, build target OdroidGoAdvance).

| Property | Value |
|---|---|
| Kernel | `5.10.160-g3ee18cae74dc-dirty`, Rockchip vendor tree, Android-derived |
| Module stamp | `5.10.160-g3ee18cae74dc-dirty SMP mod_unload aarch64` |
| Module checks | no signing, no symbol version checks |
| Front end | EmulationStation with RetroArch |
| System layout | read-only squashfs `SYSTEM` file, writable `/storage` |

Card layout (52.4 GB card):

| Partition | Format | Size | Holds |
|---|---|---|---|
| `EMUELEC` | FAT | 2.1 GB | kernel, device tree, `SYSTEM` image |
| (unnamed) | ext4 | 1.6 GB | settings, mounted at `/storage` |
| `EEROMS` | FAT | 48.1 GB | games, mounted at `/storage/roms`, 99% full as shipped |

What the stock firmware lacks:

- **SSH.** The settings file says enabled; the server program is absent from the image.
- **Realtek wifi.** Only MediaTek USB wifi drivers are present (MT7601U, MT7610U, MT7612U, MT7663U).
- **Bluetooth.** Nothing in the kernel or the userland.
- **A package manager.**

What it has that matters:

- USB gadget support built in: ACM serial, RNDIS, mass storage.
- RTL8152 USB ethernet built in.
- bash, Python 3.11, curl, wget, mpv, ffmpeg, vlc.
- User systemd units from `/storage/.config/system.d/`.
- A Ports menu that runs any `.sh` file in `/storage/roms/ports_scripts/` as root.

## Quirks

- **The boot hook is disabled.** `/storage/.config/custom_start.sh` is commented out in this build and never runs. Use systemd units instead.
- **A dongle plugged in at power-on is not detected.** Its first USB enumeration fails and is not retried. Switching the port's mode to `peripheral` and back to `otg` re-detects it.
- **The router refuses a fast reconnect.** After a drop, the first re-association is rejected (status 8) and the network manager does not try again by itself.
- **The menu can hang when joining wifi.** It waits on `connmanctl scan wifi`, which can stall. Killing that process releases the menu.
- **The menu exposes the wifi password.** It passes the password to a helper as a command-line argument, visible to anything that can list processes.
- **OTG toggles print a kernel warning.** The vendor's RK817 charger driver logs "Unbalanced enable for IRQ" on every host-mode change. It predates any change made here.
