# Inro: pre-seed notes

Raw material for the seed (Kamae 1). These are the decisions, preferences and open questions from the bring-up conversation of 2026-12-25, recorded so the seed session starts from them. Nothing here is a commitment until the seed says so.

## Where the idea came from

Andrew owns a cheap Linux games handheld and wants it to be, in part, a Home Assistant controller. Getting a shell on it took a day (see `docs/bring-up.md`). During that work the idea grew from "control Home Assistant from this" into a small product.

## What Andrew has said he wants

Stated by him, in his words where quoted:

- **A home controller.** "I wanna be able to control all the lights and all the speakers and all the rooms in the house."
- **An audiobook player.** An Audiobookshelf client on the device. It must play on the handheld itself, through its speaker or headphone jack, and also send playback to HomePods on the network. Both, not one or the other.
- **A homelab monitor.** He runs Uptime Kuma and Komodo, plus tools of his own.
- **Cameras.** "It would also be amazing if we could watch videos like my cameras on it." His cameras serve RTSP, and he uses Scrypted to bring them into the Apple Home app.
- **Games as one tile.** His own choice of games, and a C64 emulator. He does not care much about the bundled games.
- **For others, not only for him.** "This is for me and others."
- **The seller's system gone.** "I hate their system. And it's bloated. I'd like to replace it with a more sane one with just my game images."
- **People can run their own things on it.** He is not sure these need to be "plug-ins".
- **No reinvention.** If a light, good community games stack exists, use it and call it as an app.

His Home Assistant runs as a container. He does not yet run Music Assistant.

## Shape proposed so far

Proposed by Claude during the conversation; Andrew has engaged with these but not signed off on them as a design.

- **A shell of full-screen app tiles**, driven by the gamepad. An app is a folder with a name, an icon and a command. The shell launches it and takes the screen back when it exits. Home, Books, Lab, Cameras and Games are the apps that ship by default; anyone can add a folder of their own. This replaces the earlier "plug-in" idea.
- **A community games firmware as the base**, not a from-scratch system. The games are emulators (RetroArch, optionally under EmulationStation); rebuilding that stack with graphics acceleration would be a large job that produces nothing new. Candidates: dArkOS or ArkOS (ordinary Debian or Ubuntu underneath, with a package manager), and ROCKNIX (believed to be a sealed read-only image; not verified).
- **Native apps, not web pages.** The device has no touchscreen, keyboard or mouse, about 1 GB of memory and a 720×720 screen. Each app talks to its service's API directly.
- **Music Assistant for room playback.** A server in the homelab that has an Audiobookshelf provider with two-way progress sync and, since version 2.7, plays to AirPlay 2 speakers including HomePods. The handheld asks it to play a book in a room. There are reports of rough edges with HomePods, so this needs a test on Andrew's own speakers.
- **Ship as an app first.** A shell that installs on existing handheld firmwares reaches the whole family of devices. A custom OS image serves one board. The image is then packaging for a specific unit.

## Audience

The certain audience is one person and one device. Beyond that: people who own a cheap Linux handheld and run Home Assistant. Claude's guess is tens to a few hundred users if published, with no data behind the number.

A search on 2026-12-25 found no existing gamepad-driven Home Assistant client for this class of handheld. The nearest things were a voice-assistant audio player running on an R36S, and an Android remote running a dashboard in a browser.

## Name

Inro. Proposed by Claude; confirmed by Andrew on 2026-12-26. An inrō (印籠) is the small case worn hanging from the sash, made of stacked compartments, each holding something wanted within reach. Written without the macron for a public project.

Alternatives offered: Temoto (手元, "at hand"), Sensu (扇子, the folding fan).

## Open questions for the seed

1. (Settled by test: ArkOS and dArkOS both boot on this board; see `docs/base-firmware-test.md`. The proposed base is a lean image of the 5.10 kernel and boot loader with a minimal Debian 13, prototyped on the dArkOS card.)
2. Does the shell replace the games menu at boot, or sit beside it? Andrew said earlier he wants games as one tile, which implies the shell is what boots.
3. What does "run their own stuff" need beyond the app-folder convention? A way to install apps from the device, or is copying a folder enough?
4. (Settled: the name is Inro.)
5. Which devices beyond this one are in scope for a first release?
6. Wifi and Bluetooth hardware: is an internal module worth pursuing? Andrew asked about mounting the dongle inside the case. The device tree declares a second USB host controller and an SDIO wifi slot; neither is confirmed wired.
7. (Settled: the board is printed `R36S-V20 2025-05-18` and carries the R36 Max's 720×720 panel.)

## Constraints already known

- The first unit's stock kernel is the only one proven to drive its screen, buttons and sound. Anything that replaces the kernel has to re-prove all of them.
- The unit's only network is a 2.4 GHz USB dongle on its single data port, so that port is not free for anything else.
- Settings space on the stock card layout is 1.6 GB.
