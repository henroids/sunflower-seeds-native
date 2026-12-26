# What each build changed

Every build of the test app since 0.2.73, newest first, with what came of it, also when it didn't help. Numbers are frames a
second on the field, from the logs: [test results](test-results.md). Below it, the [official app](#the-official-app) and the
[builds before 0.2.73](#before-0273), whose releases are gone.

A build without a row here stops at once: `scripts/build_row.py` looks for it first. "Looks" and "Docs" change nothing in
how the game runs.

## The test app

| Build | Change | Result |
|---|---|---|
| 0.2.212 | The speed test of 0.2.209 is out again | Runs as before the test |
| 0.2.211 | Looks: the test app's icon is upside down, to tell it from the official app | 49.5 on the Duo in 13 minutes, half of them with the first work sooner |
| 0.2.210 | The app is no longer tied to 26: Home, the drivers page and the settings follow the game played last, and the builds take every year with a profile. The Windows installer is MLB The Show Setup now, in the app's look, and can put the person's files in the Recycle Bin once the finished `.nup` passed its check. Since later the same day its folder holds everything for the device: the game, the app, the recommended driver, the keys and the firmware | Not played on its own |
| 0.2.209 | Speed test: the graphics chip gets the first part of its work sooner, on and off every 6 seconds by itself; both sides are in the log. A double-click installer for Windows, `Install-MLB-The-Show-26.cmd` | **No difference** on the Duo, played on 0.2.211: 49.8 with it, 49.7 without, over 31,000 frames. Out in 0.2.212 |
| 0.2.208 | Fix B of 0.2.206 is built in, and the Pants under gear test is gone | **Fixed** the knee spike: none in 33 pitches of the owner's recordings with Fix B |
| 0.2.207 | Pants under gear starts on Off: the step that made the knee spike is left out | No spike, but a white jersey shows through the catcher's chest protector when he leans. Thor 52.7 |
| 0.2.206 | Two fixes for the knee spike, live in the side panel: cloth past the pad's edge is left alone (Fix A), and moves at most half as far too (Fix B) | Fix A still had small spikes. **Fix B is clean** at the knees and the chest |
| 0.2.205 | The seed in the in-game menus where the game has no picture (the game menu and the second screen's copy of it) | Waits for a look |
| 0.2.204 | Peanuts Native's engine changes up to 2026-12-25 (4c2f71a9b): textures the game gives up leave the engine's list, safer saves, the gyroscope after deep sleep, screen errors. The 0.2.203 pants-under-gear choice is unchanged | **Fixed** the growing list: it levels off near 7,300 textures in 85,000 frames. Speed as before: Thor Docked 48.1 over three amateur games, Duo Handheld 46.5 |
| 0.2.203 | The step that keeps the pants behind the gear is changed, with a live choice in the side panel. Install guide, hand-off page | **Didn't help:** the spike stayed with New, Original and Strict. It goes with Off, so the step is the cause |
| 0.2.202 | Logs go up only at the press of a button. The graphics load is not asked for again once Android has refused it | Waits for a test |
| 0.2.201 | Two checks of the original project taken out. No change to the app | |
| 0.2.199, 0.2.200 | The project's checks and docs brought in line | |
| 0.2.197, 0.2.198 | Home without the Continue card | The owner found it redundant beside Play |
| 0.2.195, 0.2.196 | Temperature shown as the chip's steady average, not its hottest spot | Xperia 51.7, about as before |
| 0.2.191, 0.2.192 | Crowd control can't be undone by the last game closing, and the log says whether it was on | **Works** |
| 0.2.189, 0.2.190 | On-screen controls hidden on every device until a touch | Thor 52.3 |
| 0.2.187, 0.2.188 | Frame generation gets the faster screen rate it needs | Not tried in a game: the owner leaves it off |
| 0.2.185, 0.2.186 | On-screen controls hidden at the start on the Thor and the Duo | Every device since 0.2.189 |
| 0.2.183, 0.2.184 | Docs and tests after the rebuild | Duo 46.0 and 47.8 |
| 0.2.181, 0.2.182 | Each frame goes to the graphics chip in fewer pieces, as before the rebuild | **Helped:** Duo 47.0, and cool all game |
| 0.2.180 | The created player's skin and hair colours back | **Works.** Duo 45.9, with the crowd drawn 35.4 |
| 0.2.177, 0.2.178 | The screen at 60 Hz while playing, as before the rebuild | **Helped** together with 0.2.180: Duo from 35 to 46 |
| 0.2.175, 0.2.176 | The seed on every screen. Player models' packed values read as whole numbers, against the knee spike | **Broke something:** white skin and blonde hair on the created player. The spike stayed |
| 0.2.173, 0.2.174 | The seed and the scoreboard look in every menu. One copy shared between bindings, against the knee spike | The spike stayed. Duo 35.1, slower than before the rebuild |
| 0.2.171 | **Rebuilt on the newest Peanuts Native** of December 22 | Duo 37.5: slower at first. See 0.2.177 and 0.2.181 |
| 0.2.164, 0.2.165 | Docs | Duo 47.3, 38.0 and 40.5 in three games, Xperia 53.6 |
| 0.2.163 | 2ND SCREEN is the same switch as Bottom screen in Settings | Two long Xperia games, with YouTube running beside them: 38.8 and 41.0 |
| 0.2.162 | The game keeps its sound while a video plays on the other screen | **Works.** Thor 45.3 over 29 minutes |
| 0.2.161 | Looks: a square highlight for the controller | |
| 0.2.160 | Second screen as a switch in the side menu, also during a game | |
| 0.2.159 | 2ND SCREEN off really leaves that screen to Android | Before, the stats page stayed |
| 0.2.158 | Settings changed during a game are no longer undone afterwards | |
| 0.2.157 | The second screen's stats page keeps its choices | |
| 0.2.153 to 0.2.156 | Home: a switch for the second screen. The seed for a game without an icon | |
| 0.2.152 | Docs | Xperia 56.3 and 56.5, Duo docked 28.2 |
| 0.2.151 | Rebuild, Import again and Update shaders hidden: they would break a working game | Xperia 48.2 over a whole game of 38 minutes |
| 0.2.149, 0.2.150 | Looks: Crowd control under Speed | |
| 0.2.148 | The anti-aliasing switch taken out | |
| 0.2.145 to 0.2.147 | A switch to skip the last two passes over the picture | **Didn't work:** black skin in some shots, and no clear gain |
| 0.2.144 | **Duo: Turnip Gen8 V39 with the options that make it clean** | **Fixed** the noise blocks and the flicker |
| 0.2.143 | Duo: two compiler options together (`nopreamble,nouboopt`) | **Clean,** 40.1 on its first run |
| 0.2.142 | Duo: `nopreamble` alone | No flicker, but long spikes from the batter. 41.5 |
| 0.2.141 | Looks: a label | |
| 0.2.140 | Duo: `nouboopt` alone | Still flickers |
| 0.2.139 | Duo: `nodescprefetch` alone | Still flickers |
| 0.2.138 | Duo: all test options out, driver V39 | No noise blocks. 50.1, but menus and headshots flicker |
| 0.2.137 | Looks: four boxes of one size | |
| 0.2.136 | Duo: the driver loads each effect's settings without shortcuts | Noise blocks fewer, not gone. 36.9 on T30 |
| 0.2.135 | Duo: the driver's shader cache off | No help |
| 0.2.134 | Duo: data between threads passed the original way | No help |
| 0.2.132, 0.2.133 | Looks: Home without a filter row, Version 1.0.19 | |
| 0.2.131 | Duo: the driver's compiler in its safest mode | Fewer noise blocks, but only 29.0 |
| 0.2.130 | Duo: graphics steps without fixed thread groups | No help |
| 0.2.129 | Duo: the game's own pictures copied another way. Logs of two devices no longer overwrite each other | No help with the noise |
| 0.2.128 | Compares the noisy pictures' data between the devices | The files' data are the same on both |
| 0.2.127 | The wait of 0.2.125 out. Looks for texture changes the app missed | None were missed |
| 0.2.125, 0.2.126 | Videos uploaded only when complete, against the noise blocks | **Wrong guess:** the blocks stayed, and videos got choppy |
| 0.2.122 to 0.2.124 | Docs. Logs every texture upload | |
| 0.2.121 | **Duo: no tiled rendering, set by the app** | **Fixed** the skin flicker |
| 0.2.120 | Duo: only tiled rendering off | **Found it:** no flicker, 45.0, no cost |
| 0.2.119 | Duo: only early depth off | Still flickers |
| 0.2.118 | Duo: only `nouboopt` | Still flickers |
| 0.2.117 | Duo: three options at once | Led to one test for each: the next three builds |
| 0.2.116 | Duo: full-precision effects | Still flickers |
| 0.2.114, 0.2.115 | Duo: pictures without compression | Still flickers |
| 0.2.113 | Looks: the seed fills up while effects are prepared | |
| 0.2.111 | Duo: a full wait after every step | Still flickers. Thor 54.0 |
| 0.2.106 to 0.2.110 | Docs and texts | Duo on 0.2.109: 43.5 handheld, 33.6 docked |
| 0.2.105 | **A larger table for pictures:** the game used a number past its end | **Fixed** the menu flicker and a texture error |
| 0.2.104 | The log says why a sound output is lost. Home shows the game as a card | Xperia 51.3 over 18 minutes: 60 at first, 43 when hot |
| 0.2.98 to 0.2.101 | Looks after the merge: the scoreboard row's buttons, no building on the phone | Xperia 56.6 handheld, 48.6 docked |
| 0.2.96, 0.2.97 | **Newer engine from Peanuts Native** (0.1.8) | **Helped** the Xperia: 41.9 to 56.6 |
| 0.2.95 | Looks: an icon | |
| 0.2.94 | The graphics chip starts sooner on every frame, for every game | |
| 0.2.93 | Looks: icons | Thor 53.0 |
| 0.2.92 | The graphics chip starts sooner in this game. A measuring tool off | **Helped a little:** Thor 51.7 to 54.1 |
| 0.2.91 | Docs | Duo 31.8, Xperia handheld 41.9 |
| 0.2.90 | The log shows what the game waits for | Thor 51.7, Xperia docked 32.2, both without the crowd |
| 0.2.87 to 0.2.89 | Looks: Crowd control's icon and place | |
| 0.2.86 | **Crowd control:** hides the crowd in the stands | **The largest gain:** Thor 35 to 52 |
| 0.2.85 | Docs | |
| 0.2.84 | The measuring tool of 0.2.82 really turns on | Duo 24.0 on T30, Thor 35.2 |
| 0.2.83 | Docs | Duo, first game: 26.0 |
| 0.2.82 | The fastest core back to the graphics thread. A measuring tool for the main thread | |
| 0.2.81 | The fastest core for the game's main thread | **Slower:** Thor 34.0 to 31.8 |
| 0.2.80 | The log says whether fast cores are on | Thor 34.0, Xperia 19.7 |
| 0.2.78, 0.2.79 | Looks: Home's header | Thor 34.0 |
| 0.2.77 | Times the graphics chip's work | |
| 0.2.76 | Looks: the side panel | |
| 0.2.74, 0.2.75 | Logs sent from the app | Works. Xperia, first game: 17.9 |
| 0.2.73 | "What's new" lists the changes of every update | |

No release: 0.2.102, 0.2.103, 0.2.112, 0.2.166 to 0.2.170, 0.2.172, 0.2.179, 0.2.193 and 0.2.194. Those builds failed or were
stopped. Two numbers in one row are mostly the same app built twice.

## The official app

It gets what was played in the test app first.

| Version | Date | Test builds it holds |
|---|---|---|
| 1.0.52 | 2026-12-26 | to 0.2.208 |
| 1.0.51 | 2026-12-26 | to 0.2.207 |
| 1.0.50 | 2026-12-26 | to 0.2.204, with Pants under gear starting on Original |
| 1.0.49 | 2026-12-23 | to 0.2.201 |
| 1.0.48 | 2026-12-23 | to 0.2.190 |
| 1.0.47 | 2026-12-23 | to 0.2.184: the rebuild |
| 1.0.45 | 2026-12-01 | to 0.2.165 |
| 1.0.44 | 2026-12-01 | to 0.2.164 |
| 1.0.43 | 2026-11-30 | to 0.2.163 |
| 1.0.42 | 2026-11-28 | to 0.2.162 |
| 1.0.41 | 2026-11-26 | to 0.2.152 |
| 1.0.40 | 2026-11-26 | to 0.2.144: the Duo clean on V39 |
| 1.0.39 | 2026-11-26 | to 0.2.124: the flicker fixes |
| 1.0.36 to 1.0.38 | 2026-11-25 | to 0.2.110 |
| 1.0.32 to 1.0.34 | 2026-11-25 | to 0.2.107: Crowd control |

1.0.35 and 1.0.46 have no release.

## Before 0.2.73

From 2026-11-18 to 24. The releases are gone; what is known comes from the logs and the
[page on skin and hair](../mlb-the-show-26-skin-and-hair.md).

| Build | Change | Result |
|---|---|---|
| About 0.2.60 to 0.2.72 | The scoreboard look, the bulb seed, Home's bulb board | In both apps since 2026-11-24 |
| 1.0.24 | Small pictures made by the graphics chip are kept as long as the game may read them | **Fixed** the black arms and hands on a loaded career |
| 1.0.6 to 1.0.20 | Several fixes on a guess for the black skin | None applied. Taken out again |
| 0.2.30 | Colours carried over before the hair's own step, too | **Fixed** hair tips and beards. Thor 34.5 |
| 0.2.29 | The game reads the skin tone picture the graphics chip made | **Fixed** the black faces |
| 0.2.21 to 0.2.28 | A search in the lighting | **Wrong track:** about 15 builds. Thor 32.8 on 0.2.26 |
| 0.2.20 | Pictures compressed on the graphics chip are carried over | **Fixed** the player editor's empty model. Thor 33.4 |
