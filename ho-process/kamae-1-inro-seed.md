---
title: "Inro — Project Seed"
type: seed
stage: kamae
status: accepted
tags: [inro, handheld, home-assistant, embedded-linux]
created: 2026-12-26
---

# Inro

An inrō (印籠) is the small case worn hanging from the sash, made of stacked compartments, each
holding something wanted within reach.

**Status: accepted.** Written on 2026-12-26 from the pre-seed notes, the device documents and three
rounds of conversation, and revised on his reactions. Accepted by Andrew on 2026-12-26.

**Soul.** A sealed forty-dollar toy, taken apart and made into something that belongs to the house
instead of to a company or to one person's phone.

**Body.** A games handheld that starts up into a grid of full-screen tiles, worked with its
buttons: the lights, a bedtime story on the bedroom speakers, the cameras, and the games.

---

## 1. The Problem

I have wanted a control surface for my house since I started automating it. What I have is my
phone. The phone can do everything, and it is the wrong object for the job in four ways.

It is mine. My wife has hers, and the children do not have one to run the house from. Turning off the bedroom lights or starting a bedtime story is a household act, and the thing
that does it is a personal device that leaves the room when its owner does.

It is a screen full of everything else. Picking it up to dim a light puts me in front of mail and
messages.

It has no buttons. Nothing on it can be worked by feel, in the dark, or by someone who has never
seen my setup.

It is not mine in the other sense. The Home app, the account behind it and the cloud services it
leans on belong to Apple. I can use them; I cannot change them, and I cannot see inside them.

Then a cheap games handheld arrived, free. It has a screen, a d-pad, a speaker, a battery and
Linux underneath. It also came with a seller's firmware I dislike: bloated, closed in odd places,
shipped without the SSH server its own settings claim to have. Getting a shell on it took a day
and was fun. The problem I care about is partly the house and partly that: I want to be able to
take a small sealed machine and make it do what I want.

## 2. The Landscape

**Phones and the Apple Home app.** Complete and polished. Personal, account-bound, closed. This is
what I use now and what Inro sits beside.

**Home Assistant dashboards on a wall tablet or in a browser.** The usual answer to "a shared
control surface". They need touch, a fixed mounting place and a browser. This handheld has no
touchscreen and about 1 GB of memory; a browser dashboard on it would be slow and unusable with a
d-pad.

**Gamepad-driven Home Assistant clients for this class of handheld.** A search on 2026-12-25 found
none. The nearest things were a voice-assistant audio player running on an R36S and an Android
remote showing a dashboard in a browser. One search is thin evidence; a second, wider look belongs
before the System Design.

**Community handheld firmwares: ArkOS, dArkOS, ROCKNIX.** These exist to play games. They already
drive this family of boards, which is their value to me. ArkOS and dArkOS were both booted on my
unit (`docs/base-firmware-test.md`). ArkOS has the kernel and boot loader that suit the board on
top of an Ubuntu release that left support in 2020. dArkOS has Debian 13 on top of an older kernel
that sees less of the memory. Both are several gigabytes of emulators I do not need. ROCKNIX is
believed to be a sealed read-only image; I have not checked.

**Music Assistant.** A server that runs beside Home Assistant, reads an Audiobookshelf library with
progress synced both ways, and plays to AirPlay speakers including HomePods. I do not run it yet.
There are reports of rough edges with HomePods.

The gap: nothing turns one of these handhelds into a household remote, and nothing I have found
offers a lean, current system for them whose front door is something other than a games menu.

## 3. The Vision

Inro makes a cheap games handheld into a remote for the house that anyone in the family can pick
up. It starts into a launcher of tiles. Each tile opens a full-screen app worked entirely with the
buttons. Home turns lights and speakers on and off, room by room. Books plays an audiobook on the handheld
or on the speakers in a room. Cameras shows the cameras. Lab shows whether the homelab is healthy. Games
plays games.

It talks to the services I run myself (Home Assistant, Audiobookshelf, the cameras' own streams)
and to nothing I do not run.

Someone else with one of these handhelds and a Home Assistant of their own can put Inro on a card
and have the same thing, then add tiles for whatever they run.

## 4. Audience

**The household.** Me, my wife and two children. The unit lives in the
bedroom, moves around the house, and comes on trips. What they would do with it: turn off the
bedroom lights, look at the cameras, start a bedtime story. Everyone can reach every tile; there
are no per-person limits.

**Others.** Someone who runs Home Assistant or something like it, has or buys one of the common
RK3326 handhelds (the R36S and its many clones), and is comfortable writing an image to a card and
using SSH. This is a geeky audience and Inro does not try to widen it. Nobody has measured how many
such people there are; an earlier guess of tens to a few hundred has no data behind it.

**AI agents acting for either.** I would sooner let an AI set the thing up and add tiles than build
an installer. The repository and the app convention are written so an agent with SSH can do that
work.

## 5. Identity

Inro. Confirmed on 2026-12-26. Each compartment of an inrō holds one thing wanted within reach,
which is what a tile is. Written without the macron for a public project. Alternatives considered:
Temoto (手元, "at hand") and Sensu (扇子, the folding fan).

## 6. Project Nature and Intent

Open source under MIT, in `sageframe-no-kaji/inro`, public since 2026-12-26. Software
Inro runs alongside (kernel, drivers, emulators) keeps its own licence.

It is a personal tool, a household object and a learning vehicle, in that order of certainty. The
learning is guaranteed and the household use is what I am aiming at. If the finished thing worked
and nobody picked it up, the project would not have failed. This is a fun project on a free
device, and that sets how much ceremony it deserves.

## 7. Architecture Direction

Opinions, to be decided in the System Design.

- **A lean image.** The 5.10 vendor kernel and boot loader that drive this board, with a minimal
  Debian 13 on top. ArkOS proved the first half on my unit and dArkOS the second, separately. They
  have not been proven together. Prototype on the dArkOS card.
- **The launcher is what boots.** Games is one tile among the others.
- **Apps are folders.** A name, an icon and a command. The launcher starts the command full-screen
  and takes the screen back when it exits. Home, Books, Lab, Cameras and Games ship by default.
  There is no plug-in API.
- **Native programs.** Each app talks to its service's API directly. No browser.
- **Books has three ways to make sound, and all three are wanted.** In order of preference for
  reaching a HomePod:
  1. The handheld plays the book and sends its own sound to the HomePod over AirPlay. Preferred,
     because nothing else has to be running. Whether a Linux AirPlay sender holds a HomePod
     reliably is unknown, and the handheld has to stay awake and in range for the whole book.
  2. The handheld asks Home Assistant to play the book in a room, with Music Assistant fetching it
     from Audiobookshelf and doing the playing. The handheld can sleep once the story starts.
  3. The handheld plays the book on its own speaker or headphones.

  Audiobookshelf keeps the place in the book whichever way is used.
- **Sleep is the normal state.** The unit is woken far more often than it is started cold, so wake
  should be as fast as the board allows and sleep should cost as little battery as it can.
- **Cameras are read as RTSP** straight from the cameras or from Scrypted, without passing through
  Apple Home.
- **Tailscale is on the image**, so the unit reaches home from anywhere. Other VPNs can be added by
  whoever wants them.
- **RetroArch is an optional install**, called as an app. No reinvention of the games stack.
- **Family of boards, one image.** Board-specific files (kernel, boot loader, device tree) sit in a
  folder per board, the way dArkOS does it. The launcher and apps are the same everywhere, and can
  also be installed onto a stock dArkOS for boards the image has not reached.
- **Adding an app is copying a folder over SSH.** The convention is documented precisely enough for
  an AI agent to follow. Nothing on the handheld serves agents: no MCP server, no web page.

## 8. Constraints

- 1 GB of memory, four Cortex-A35 cores, a 720×720 screen, no touch, no keyboard.
- Storage is the microSD card only.
- The only network is a 2.4 GHz USB wifi dongle on the single data port, so that port is free for
  nothing else. There is no Bluetooth.
- No microphone has been found. The sound chip has a microphone input that the board description
  routes to the headphone jack, and recording from it with nothing plugged in gives silence
  (checked 2026-12-26).
- The board is printed `R36S-V20 2025-05-18` and carries a 720×720 panel, a combination no
  community firmware lists. Board files had to be chosen by comparison and the speaker needed a
  fix.
- The vendor's 5.10 kernel is the one that sees all the memory and suits the boot loader. It is
  Android-derived and comes without matching public source for this exact build.
- The handheld is on the IoT wifi because dArkOS cannot join the mixed WPA2/WPA3 trusted network.
- I do not run Music Assistant yet, and no AirPlay sender has been tried on the handheld. The
  HomePod requirement rests on software untested in my house either way.
- One unit, one builder, spare time.

## 9. Scope Boundaries

**The first version is:**

- The lean image booting into the launcher on my board.
- Home: lights on and off by room.
- Books: pick an audiobook and play it on HomePods in a room. This one is required. Without it
  there is no first version. Direct AirPlay from the handheld is the preferred route and Home
  Assistant with Music Assistant the second; the first version needs one of them working.
  Playing on the handheld's own speaker comes with it if it is cheap and does not hold it up.
- Cameras: one live feed.
- Tailscale installed.

**After the first version:** Games (RetroArch), Lab, whichever audio routes the first version left
out, more boards, a microphone, internal wifi.

**Inro is not:**

- A games firmware. Games are a tile, and the existing firmwares do that job well.
- A Home Assistant dashboard or a general Home Assistant client. It shows what a d-pad can work.
- A plug-in platform or an app store.
- A voice assistant. If the unit gets a microphone, an assistant could run on it as a separate
  project using the same software base.
- A product for people who do not want to use SSH.

## 10. Success Criteria

1. My wife or the older child picks it up, turns off the bedroom lights and starts a bedtime
   story on the bedroom HomePods, without being shown how.
2. A stranger with the same board gets from a blank card to a working tile against their own Home
   Assistant, using only the repository.
3. Picked up asleep, the launcher responds within about three seconds of a button press, and a
   charged unit left asleep is still usable days later. From cold it starts faster than dArkOS
   does on the same card. The exact figures are set once the board's sleep has been measured.
4. Away from home on another network, the Home tile still turns a light off, over Tailscale.
5. An AI agent given the repository and SSH access adds a new tile without my help.
6. I can rebuild the image from its parts on a clean machine and explain what each part is for.

## 11. Where I'm Starting From

I am an architect and systems designer who began writing software in late 2025. I have shipped a
computer-vision system that runs around the clock, mostly in Python. I run a homelab with Home
Assistant in a container, Audiobookshelf, Scrypted, Uptime Kuma and Komodo.

On this device, done with Claude over two days: a root shell on the stock firmware, a wifi driver
cross-compiled against the vendor kernel, two community firmwares booted, a device tree edited to
make the speaker work. I followed that work and directed it; I could not yet repeat it alone.

New territory: assembling a Linux image from a kernel, a boot loader and a root filesystem; device
trees; graphics on a small board without a desktop; writing a native full-screen program driven by
a gamepad; Music Assistant; and anything involving a soldering iron.

## 12. What I Want to Learn

- To build a Linux image from parts and know what each part does.
- To understand the hardware: what is on the board, how the system finds out, and how to read a
  device tree.
- To write a native graphical program for a small screen.
- How to get a sealed system to do what I want, as a repeatable skill.
- Possibly hardware work: adding a microphone and moving the wifi inside the case.

Because learning is a goal, the build should not hand the image and the hardware work to an
existing firmware just to get tiles on screen sooner.

## 13. Open Questions

1. Does Debian 13 run on the 5.10 vendor kernel on this board, with graphics acceleration? Each
   half is proven and the pairing is not. Everything else stands on this.
2. Can the handheld send its own sound to a HomePod over AirPlay and hold it for a whole book? If
   not, does Music Assistant play an Audiobookshelf book to the HomePods reliably when asked
   through Home Assistant? The first version depends on one of these and neither has been tried.
   AirPlay runs over wifi and finds speakers by local-network discovery, so the handheld has to be
   on a network from which the HomePods can be discovered; it is currently on the IoT wifi.
3. What draws the launcher and the apps? Language and graphics library are undecided, and memory is
   tight.
4. What does the Home tile show? "All the lights and all the speakers in all the rooms" needs a
   shape a d-pad can move through, and a way to say which rooms and devices appear.
5. How do secrets (the Home Assistant token, the Tailscale key, the wifi password) get onto a
   freshly written card, and where do they live so that a published image holds none?
6. What do the instructions for an AI agent have to contain for it to add a tile unaided, and
   where in the repository do they live?
7. Is there a microphone, or room for one? A headset with a mic in the jack, or opening the case,
   would answer the first half.
8. Are the second USB controller and the SDIO wifi slot in the device tree wired to anything? Open
   the case.
9. Which boards beyond mine get tested, and by whom?
10. What does the unit do when it cannot reach home at all: which tiles still work?
11. Two freezes under ArkOS after something was plugged in are undiagnosed. Do they follow the
    5.10 kernel into the lean image?
12. Does this board suspend and wake properly on the 5.10 kernel, how long does wake take, and
    how much battery does a day asleep cost? Does wifi come back by itself after a wake?
