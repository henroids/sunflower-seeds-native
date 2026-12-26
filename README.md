<h1 align="center">Sunflower Seeds Native</h1>

<p align="center">
  MLB The Show (Nintendo Switch) running natively on an Android handheld, from your own dump.
</p>

<p align="center">
  <img alt="license" src="https://img.shields.io/badge/license-GPL--3.0--or--later-blue">
  <img alt="platform" src="https://img.shields.io/badge/platform-Android%2013%2B-green">
  <img alt="devices" src="https://img.shields.io/badge/tested%20on-AYN%20Thor%20%C2%B7%20Xperia%201%20V%20%C2%B7%20Retroid%20Pocket%20Duo-orange">
</p>

> [!NOTE]
> An unofficial, personal fork of [Peanuts Native](https://github.com/igawa6/peanuts-native), made to play one series:
> MLB The Show, today the year 26. Not affiliated with Nintendo, Sony Interactive Entertainment, MLB, Peanuts Native, Banana Native or
> nxnative. It contains no game code, firmware or keys. Almost all of the code changes were written by an AI coding
> assistant; see [AI use](#ai-use).

> [!TIP]
> Setting it up for the first time? Follow [Installing, step by step](peanuts-docs/players/install-mlb-the-show.md).

## Report a problem

**[Tell us what went wrong](https://github.com/henroids/sunflower-seeds-native/issues/new/choose)**: what happened, where in the game,
your device and its GPU driver, and the log from **Settings** › **Help** › **Share log**.

- Look through the log first: it names your device and its folders, and reports are public.
- Never attach the game, a `.nup`, a pack, keys or firmware.
- [Problems already known](#status). Problems with Peanuts Native itself belong
  [there](https://github.com/igawa6/peanuts-native/issues), but only if they happen in that app too.

## What it is

Sunflower Seeds Native runs the Switch version of MLB The Show on an Android handheld without an emulator. As in
Peanuts Native, the game's own ARM64 code is rewritten once to run directly on the phone's CPU, the system services it
calls are answered by the app, and its graphics (NVN) are replayed on Vulkan with its shaders translated ahead of time.

The app is made for any year of the series. A year runs once it has a profile here, and MLB The Show 26 is the first.

The fork adds the game's profile (`games/0100AA7024094000`) and the host fixes the game needed. The main one, and the
reason for the project, was that players made in the game (create-a-player, Road to the Show) had black faces, black
skin and hair without colour. How that was tracked down and fixed is written up in detail in
**[peanuts-docs/mlb-the-show-26-skin-and-hair.md](peanuts-docs/mlb-the-show-26-skin-and-hair.md)**, for anyone porting a game that
draws into memory through one texture and reads it through another.

## Status

| | |
|---|---|
| Game | MLB The Show 26, title ID `0100AA7024094000`, **update 1.0.19 (v1245184) only** |
| Works | Boot, menus, exhibitions, Road to the Show (new and loaded careers), create-a-player with correct skin, faces, hair colour and beards (since 1.0.24) |
| Known issues | Phones slow down as they heat up; the sound can stay off after a phone call comes in during a game; once, real players' skin was black in one session and right in the next (not reproduced). The full list is in the [game's note](games/0100AA7024094000/README.md#open) |

### Tested devices

Frame rates on the field in an exhibition, with **Crowd control** on (below), from the logs of the app's builds of
2026-11-25 (official 1.0.34 and the matching test builds), with the first games on the newer Peanuts Native base
(2026-12-23 and 24: the Duo on 0.2.182, the Thor on 0.2.190, the Xperia on 0.2.196).

| Device | GPU driver | Docked (1080p) | Handheld (720p) | Notes |
|---|---|---|---|---|
| AYN Thor (Snapdragon 8 Gen 2) | Turnip Gen8 V39 | about 52 fps over an 11-minute game (slowest tenth of the time 45), and it stays cool | not measured | The CPU clocks stay at their tops (no throttling) |
| Sony Xperia 1 V (Snapdragon 8 Gen 2) | Turnip Gen8 V39 | about 49 fps (2 minutes, 0.2.98) | 54 to 60 at the start, about 43 when hot (51 on average over 18 minutes, 48 over 38 minutes); about 52 over a short game on the newer base, as before | Throttles as it heats up, in both modes |
| Retroid Pocket Duo (Adreno 722) | Turnip Gen8 V39 | about 28 fps (0.2.152) | about 47 fps over a 15-minute game (slowest tenth of the time 41 fps), and it stays cool | Clean with V39 and the settings the app sets for it (since 0.2.144). On Mr. Purple T30 (about 45 fps) streamed portraits showed blocks of noise. Its GPU is the limit (about 17 ms a frame) |

**Every measured game, what was compared and what was never tested: [test results](peanuts-docs/project/test-results.md).** What each
build changed and what came of it: [build history](peanuts-docs/project/build-history.md).

Versions 0.2.N are [test builds](#test-builds); every fix named here is in the official app too.

With the crowd drawn, the field runs at about 34 fps on the Thor, 20 on the Xperia and 24 on the Retroid Pocket Duo
(builds before 1.0.34).

### Recommended setup

From the test runs of 2026-11-25 and 26 (every log is summed up in the [game's note](games/0100AA7024094000/README.md#performance)):

| | AYN Thor | Sony Xperia 1 V | Retroid Pocket Duo |
|---|---|---|---|
| GPU driver | Turnip Gen8 V39 | Turnip Gen8 V39 | Turnip Gen8 V39 |
| Crowd control | On | On | On |
| Mode | Either; Docked holds about 53 fps | Either (both slow to about 44 fps as the phone heats up) | Handheld (Docked is about 28 fps) |
| Use fast cores | Either (no difference measured) | On (18 → 20.6 fps before Crowd control) | On |
| Everything else | Defaults | Defaults | Defaults |

The rest (Upscaler, Frame rate cap 60, Frame generation off) stays at the defaults on all three. **Use fast cores** is
in **Settings** › **Graphics** › **Speed**; Crowd control and Mode are on Home's scoreboard row.

On the Retroid Pocket Duo the app sets three driver options for this game by itself (nothing to turn on): no tiled
rendering (`TU_DEBUG=sysmem`, against the player skin flickering black; no fps cost) and, for the compiler, no preambles
and no uniform-buffer promotion (`IR3_SHADER_DEBUG=nopreamble,nouboopt`, against flickering menus and portraits, and
the spiking vertices that `nopreamble` alone brings). Other drivers ignore them. Drivers tried there: Turnip Gen8 V39 is
the only one clean with those options; Mr. Purple T30 (the recommendation before 2026-11-26, about 45 fps) draws blocks
of noise over the portraits the game makes as it plays; T23 and T26 do not start the game; Turnip Duo v5.1 flickered.

### What the tests found

- **What helped:** hiding the crowd (about a third of the field's draws; 34 → 52 fps on the Thor, 20 → 50 on the
  Xperia, 24 → 34 on the Duo docked); Handheld mode on the phones; the merge with upstream Peanuts Native (0.2.104).
- **What fixed glitches:** the larger image table (0.2.105) fixed the menu flicker and a texture error on the Duo; no
  tiled rendering on the Duo (0.2.121) fixed the skin flicker; Turnip Gen8 V39 with no preambles and no uniform-buffer
  promotion (0.2.144) fixed the Duo's noise blocks and its menu and portrait flicker.
- **What did not help** (tried and taken out): giving the fastest core to the game's main thread (the Thor got slower);
  full GPU barriers, no image compression (UBWC), full-precision shaders and no early depth (LRZ) on the Duo (none
  stopped the flicker); for the noise blocks on T30, holding video uploads, re-uploading unseen texture changes, copying
  GPU-made pictures through a buffer, one-lane subgroups, shuffles without workgroup memory and the shader cache off.
- **The newer Peanuts Native base (0.2.171, 2026-12-23).** At first about 5 fps slower on the Duo (36 against 40–47 fps):
  the new base kept the screen at 120 Hz while playing, and split each frame's GPU work into more submissions (its new
  way of timing the game's GPU timestamps). Both put back as before (0.2.180: 60 Hz while playing; 0.2.182: the game's
  timestamps one per submission): 47.0 fps over a 15-minute game, the best run on the Duo, with the device cool all game.
  On the newer base with both, the Thor and the Xperia run as before.
- **The limit now** is the game's own main thread on the CPU on the Thor (about 16 ms a frame), the GPU on the Duo
  (about 17 ms a frame against 9 ms of recording). Heat is the Xperia's limit.
- **Still open:** the sound can stay off after a phone call comes in during a game.

### Settings worth knowing

Home's scoreboard row is five buttons (on a phone held upright it scrolls sideways):

- **Crowd control**: on hides the crowd in the stands (the game still runs it and plays its sound). It is about a third
  of the field's draws, and the biggest single gain: on the Thor it took the field from about 34 to 52 fps. Also in the
  game's **Settings** › **Graphics** › **Speed**.
- **Mode**: 720p (Handheld) or 1080p (Docked). Handheld draws a third fewer pixels: more frames and less heat on a phone.
- **Driver**: the GPU driver page (pick an installed driver, or install one).
- **App**: checks for an update.
- **2nd screen** (dual-screen devices such as the AYN Thor and the Retroid Pocket Duo): the same switch as
  **Settings › Screens › Bottom screen**. On, the second screen shows the app's page (the game you are on, and the
  stats page while you play); off leaves that screen to Android (a video, a browser), also while the game plays. During a game,
  open the side panel, go to the **Display** tab, and pick **On** or **Off** under **Second screen**: it changes at once.
  The game keeps its sound while a video or music plays on the other screen, so you hear both (use the volume in
  each app to balance them). A device with one screen shows N/A.

Changes to Crowd control and Mode apply from the next start of the game; 2nd screen at once.

## Supported games

| Year | Title ID | Update |
|---|---|---|
| MLB The Show 26 | `0100AA7024094000` | 1.0.19 only |

The apps show only the games whose profile this fork carries, and each year needs one of its own. The builds take every
MLB The Show in `games/`, and each year keeps its own folder, files, settings and saves. Peanuts Native's list of the games it runs is kept in
[peanuts-docs/players/supported-games.md](peanuts-docs/players/supported-games.md).

## What you need

- An Android 13+ handheld with a Snapdragon (Adreno) GPU and Vulkan 1.3. Developed on the AYN Thor; also tested on a
  Sony Xperia 1 V and a Retroid Pocket Duo (8 GB of RAM). See [Tested devices](#tested-devices).
- **Your own** dump of MLB The Show 26 from your own Switch: the base game and update 1.0.19, as `.nsp` or `.xci` files.
- **Your own** `prod.keys` and firmware dump from the same console.
- A PC to make the game files: Windows 10 or 11, or Linux. The app does not make them on the device.

Nobody from this project will ask you for keys or game files, and none are linked from here. Do not share a `.nup`,
a pack or anything else made from your game.

## Install

You need [a device, your own game and its keys](#what-you-need), and a PC for the game files. The
**[step-by-step guide](peanuts-docs/players/install-mlb-the-show.md)** has every click, and what to do when something goes wrong.

### 1. Make the game files on your PC

**On Windows: MLB The Show Setup (recommended).** Pick your files and wait. It installs what it needs, merges the game and its
update into one `.nup`, checks it, and makes the pack. You get **one folder with everything for your device**: the game, the app,
the recommended GPU driver, and your keys and firmware.

<p align="center"><img src="peanuts-docs/images/mlb-the-show-setup.png" width="560" alt="The window of MLB The Show Setup, with every file chosen and ready to start"></p>

1. Open **[MLB-The-Show-Setup.cmd](MLB-The-Show-Setup.cmd)** and click **Download raw file**, the arrow at the top right.
2. Double-click it. If Windows warns: **More info**, then **Run anyway**.
3. If the big button says **Install Ubuntu**, click it once and restart the PC when it asks.
4. Choose your **Game**, **Update**, **prod.keys** and **Firmware**, and click **Make the game files**. It asks whether
   your keys and firmware should be copied into the folder, moved there, or left out.
5. When it says **Done**, click **Open the files** and copy the folder **Sunflower Roms** to your device. Never share it: your
   keys are in it.

<details>
<summary><b>On Linux, or by hand</b></summary>

Set up the [packer's tools](peanuts-docs/players/install-mlb-the-show.md#a-get-the-pc-ready) once. Then one command makes the `.nup`
and the pack:

```sh
PEANUTS_PYTHON=~/peanuts-env/bin/python scripts/peanuts-build.sh "MLB26.nsp" "MLB26-update.nsp" --keys ~/prod.keys
```

With the device connected over USB and `adb`, `--push` copies them to `/sdcard/Sunflower Roms/MLB The Show 26/`.
[Every step, line by line](peanuts-docs/players/install-mlb-the-show.md#making-the-game-files-by-hand).

</details>

### 2. Install the app on your device

1. Open the `sunflower-seeds-<version>.apk` in **Sunflower Roms** to install it. By hand, it comes from the
   [Releases](https://github.com/henroids/sunflower-seeds-native/releases) page (tags `sunflower-v1.0.N`). Later the app
   finds its updates itself.
2. In the app, allow file access, add your keys and firmware, and add the folder **Sunflower Roms**.
3. Pick the driver in **Settings** › **Graphics** › **GPU driver**: the `.zip` in **Sunflower Roms** › **GPU driver**. Then play.

An update of the app that needs new game files says so in its notes: make them again with the same files.

### Saves

The game saves in the app's saves folder, one folder per game. Beside each save the app keeps
working files that a sync app should leave out: `*.lock`, `*.work`, `*.new`, `*.re`, `*.restore`, `*.restore-set`,
`*.old`, `*.pend1`, `*.pend2` and `.*.copying` (in Syncthing, the folder's Ignore Patterns).

## Test builds

The branch `mlb-the-show-26` builds a separate test app (`v0.2.N`) on every push, from the
[Actions](https://github.com/henroids/sunflower-seeds-native/actions) tab. It installs beside the official app and
has the diagnostic switches used in the write-up. `main` builds the official app, from test builds that were played
first.

To send a game run's log without a cable, **Settings** › **Help** › **Send logs to GitHub** takes a GitHub key that
can write to a log repository of your own (keep that repository private: logs name the device). The in-game panel's
**Stop and send the log** then sends it at once, and **Settings** › **Help** › **Send new logs** sends the finished runs not
sent yet. Nothing is sent by itself.

## Documentation

- [peanuts-docs/mlb-the-show-26-skin-and-hair.md](peanuts-docs/mlb-the-show-26-skin-and-hair.md): the black skin and hair, and how
  they were fixed.
- [peanuts-docs/players/install-mlb-the-show.md](peanuts-docs/players/install-mlb-the-show.md): installing, step by step.
- [peanuts-docs/project/how-it-runs.md](peanuts-docs/project/how-it-runs.md): how the port works, why it is fast, and what the log says.
- [peanuts-docs/project/test-results.md](peanuts-docs/project/test-results.md) and [build-history.md](peanuts-docs/project/build-history.md):
  every measured game, and every build with its result.
- [peanuts-docs/project/handoff.md](peanuts-docs/project/handoff.md): where the project stands and how it is worked on.
- [games/0100AA7024094000/README.md](games/0100AA7024094000/README.md): the game's note (what was found, what is
  open).
- [peanuts-docs/reference/nvn-objects.md](peanuts-docs/reference/nvn-objects.md): the general mechanisms, with the other games they
  apply to.
- [peanuts-docs/development/BUILDER.md](peanuts-docs/development/BUILDER.md) and [peanuts/docs/FAQ.md](peanuts/docs/FAQ.md): the PC builder and
  the app, from Peanuts Native.
- [peanuts-docs/peanuts-native-README.md](peanuts-docs/peanuts-native-README.md): the upstream README this fork started from.

## AI use

This project was made with heavy use of AI, and it is written down here so nobody has to guess:

- **Who did what.** The project's owner, [@henroids](https://github.com/henroids), chose the goal,
  directed the work, tested the builds on his AYN Thor, Sony Xperia 1 V and Retroid Pocket Duo, and sent back logs and screenshots. The code changes, the
  analysis (logs, the game's disassembly and shaders) and the documentation, this README included, were written by
  **Claude**, an AI model by Anthropic, used through Claude Code (mainly Claude Opus and Claude Fable models). Commits
  it wrote carry a `Co-Authored-By: Claude …` line.
- **Review.** Changes were checked by building them, by the repository's tests, and by playing the game on the device.
  They were not reviewed line by line by an experienced human C or graphics programmer.
- **Mistakes.** The AI shipped several fixes based on wrong guesses before finding the real causes; they are listed
  honestly in the [write-up](peanuts-docs/mlb-the-show-26-skin-and-hair.md#the-wrong-turns) and were removed again.
- **Upstream.** Peanuts Native, Banana Native and nxnative are separate projects with their own authors; their own
  READMEs say how they were made (Banana Native's, for example, also says most of its code was written with Claude).

If you use code from here, treat it as you would any untested contribution: read it, and test it.

## Credits and license

- [Peanuts Native](https://github.com/igawa6/peanuts-native) by igawa6 and its contributors: the app, the library, the
  importer and the PC builder this fork uses (builder by intermission88). Its contributors are named in
  [CONTRIBUTORS.md](peanuts-docs/project/CONTRIBUTORS.md), what each brought in [CONTRIBUTORS.md, Features](peanuts-docs/project/CONTRIBUTORS.md#features).
- [Banana Native](https://git.eden-emu.dev/moceure/BananaNative) by moceure: running Switch games natively on Android.
- [nxnative](https://github.com/seedds/nxnative) by seedds (MIT): the base of it all.
- [nx2android](https://github.com/shirai91/nx2android) (MIT): fixes adapted upstream.

Licensed GPL-3.0-or-later, like Peanuts Native ([LICENSE](LICENSE)). Some components carry their own licenses; see
`android/NOTICE.md` and `dm/third_party/README.md`. MLB The Show is a trademark of its owners; it is named here only to
say which game this is for.
