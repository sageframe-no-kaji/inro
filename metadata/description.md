# Inro — description

A launcher and a set of button-driven tiles that turn a cheap Linux games handheld into a shared remote for a house: lights, audiobooks on the room speakers, cameras and games.

Inro targets the RK3326 family of handhelds (the R36S and its many clones) and talks only to services its owner runs: Home Assistant, Music Assistant, Audiobookshelf and the cameras' own streams. Each tile is a folder holding a name, an icon and a command; the launcher starts the command full-screen and takes the screen back when it exits. The project is in its Kamae stage: the seed is accepted and the System Design is not yet written, so there is no launcher to install.

What exists is the groundwork on one unit, a board marked `R36S-V20 2025-05-18` with a 720×720 screen. The repository records how a shell was obtained on its sealed stock firmware, which community firmwares start on it, that a Linux AirPlay sender on the handheld plays to a HomePod, that the board suspends and wakes, and that a mainline 7.1 kernel drives it by way of ROCKNIX.
