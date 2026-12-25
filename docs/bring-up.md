# Bring-up: getting a shell on the stock firmware

How the first unit went from a sealed games handheld to a machine reachable over SSH, without replacing its firmware. Done on 2026-12-25. The device facts this relies on are in `docs/device-profile.md`.

The result: the handheld joins wifi by itself about 20 seconds after power-on and accepts key-only SSH logins as root.

## What is installed on the handheld

Everything added sits on the settings partition, so the system image is untouched.

| Path on the handheld | What it is | Source in this repository |
|---|---|---|
| `/storage/netshell/8188eu.ko` | wifi driver for the RTL8188EU dongle | built by `bringup/wifi-driver/build.sh` |
| `/storage/netshell/wifi-up.sh` | boot script: load driver, recover the dongle, join the saved network | `bringup/device/wifi-up.sh` |
| `/storage/netshell/dropbear` and libraries | SSH server | Alpine Linux arm64 packages, fetched; not stored here |
| `/storage/.ssh/authorized_keys` | keys allowed to log in | per-owner; not stored here |
| `/storage/.config/system.d/handheld-wifi.service` | runs `wifi-up.sh` at boot | `bringup/device/handheld-wifi.service` |
| `/storage/.config/system.d/handheld-ssh.service` | runs the SSH server at boot | `bringup/device/handheld-ssh.service` |

Three scripts also sit in the card's Ports folder (`ports_scripts` on the games partition). They are how the first shell was obtained and remain a manual fallback: `usb-shell.sh`, `net-shell.sh`, `wifi-on.sh`, all in `bringup/ports/`.

## The route that worked

1. **Back up the card.** A raw image of the whole card, compressed, with a checksum taken during the copy and compared against the finished file.
2. **Read the firmware from the backup.** The system image is a squashfs inside the boot partition; listing it showed which drivers and servers exist. This is how the missing SSH server and wifi driver were found, before any attempt to connect.
3. **Run a script from the Ports menu.** The menu runs shell scripts as root from a FAT partition any computer can write. The first script (`usb-shell.sh`) saved a hardware report to the card: kernel configuration, boot log, live device tree, input devices. That report is `docs/stock-firmware-report/`.
4. **Build the wifi driver.** With the kernel configuration known, `aircrack-ng/rtl8188eus` was cross-compiled against Rockchip's public 5.10.160 source (`armbian/linux-rockchip`, branch `rk-5.10-rkr6`) with the version stamp set to match the device.
5. **Ship an SSH server.** Alpine's dropbear and its musl libraries, copied into a folder and started through the bundled loader, so nothing needs installing into the read-only system.
6. **Make it survive a reboot.** Two systemd units in the user unit folder.

## What did not work

- **USB serial over the cable.** The handheld's side worked: the port switched to device mode and offered a serial console. The computer never saw it, on a C-to-C cable or the A-to-C cable tried. Unresolved; the port's wiring or the cable is the suspect.
- **The dongle with the stock firmware as shipped.** No driver.
- **The stock boot hook.** Disabled by the vendor.

## Driver build notes

Three things were needed beyond a plain build, each found from the device's own logs:

- **Version stamp.** The module must carry `5.10.160-g3ee18cae74dc-dirty` exactly. The build sets it by fixing the local version string and suppressing the automatic suffix.
- **Symbol namespace.** The kernel is Android-derived and refuses a module that uses `filp_open` or `kernel_read` without importing their namespace. The build appends the import to the driver source.
- **No stack protector.** The canary offset is derived from the kernel's internal task layout, which cannot be confirmed to match the vendor's build, so the module is compiled without it.

`bringup/wifi-driver/config-diff-vs-vendor.txt` records how the build's kernel configuration differs from the device's. The differences are compiler-version probes and one vendor joystick driver; none changes the layout of shared structures.

Before the driver went on the card, every kernel function it calls was checked against the kernel image in the backup. All were present.

## Reproducing on another unit

This path depends on facts specific to this board and firmware. On a different unit, repeat step 3 first and compare the report with `docs/stock-firmware-report/` before reusing the driver: the version stamp must match exactly, and the port's mode switch lives at a board-specific path.
