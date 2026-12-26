# Test results

What the devices measured with MLB The Show 26, and what the numbers say. What each build changed is in the
[build history](build-history.md); why things are the way they are is in [How it runs](how-it-runs.md).

- [In short](#in-short)
- [The devices](#the-devices)
- [Side by side](#side-by-side)
- [What was compared](#what-was-compared)
- [Heat](#heat)
- [Seen by eye](#seen-by-eye)
- [Never tested](#never-tested)
- [How it is measured](#how-it-is-measured)
- [Every game](#every-game)

## In short

- **Crowd control is the largest gain** on every device. It is worth more than all other changes together on the Thor.
- **The Thor holds about 52 to 54** in Docked, and stays cool. The best was 54.1, on 0.2.92.
- **The Duo holds about 46 to 50** in Handheld on the newest base. In Docked it had 28.2 in its only game on the driver it uses now.
- **The Xperia starts near 60** in Handheld and falls to about 43 as it gets hot.
- **Games differ a lot.** Three games on the Duo with the same build gave 47.3, 40.5 and 38.0. A difference of a few frames
  between two builds means nothing unless it is seen again.

## The devices

| | AYN Thor | Retroid Pocket Duo | Sony Xperia 1 V |
|---|---|---|---|
| Graphics chip | Adreno 740 | Adreno 722 | Adreno 740 |
| Android | 13 | 16 | 15 |
| Driver now | Turnip Gen8 V39 | Turnip Gen8 V39, with options the app sets | Turnip Gen8 V39 |
| Rows in the table | 15 | 36 | 18 |
| What limits it | The game's main thread | The graphics chip | Heat |

## Side by side

The latest game of more than ten minutes on each device that ran alone, Crowd control on:

| | AYN Thor | Retroid Pocket Duo | Sony Xperia 1 V |
|---|---|---|---|
| Build | 0.2.190 | 0.2.211 | 0.2.151 |
| Mode | Docked, 1080p | Handheld, 720p | Handheld, 720p |
| Minutes | 11 | 13 | 38 |
| Frames a second, average | 52.3 | 49.5 | 48.2 |
| Slowest tenth of the time | 45.5 | 43.0 | 38.7 |
| Graphics work a frame | 15.5 ms | 16.4 ms | 13.0 ms |
| Processor at the end | At its top | At its top | 1.17 and 1.25 GHz, of 2.80 and 3.19 |

## What was compared

| What | On | Result |
|---|---|---|
| **Crowd control** | Duo, one build (0.2.180) | 35.4 with the crowd, **45.9** without |
| | Thor, 0.2.84 and 0.2.90 | 35.2 with, **51.7** without |
| | Xperia, 0.2.80 and 0.2.90, Docked | 19.7 with, **32.2** without |
| **Handheld or Docked** | Duo, one game (0.2.109, T30) | **43.5** Handheld, 33.6 Docked |
| | Xperia, one game (0.2.98) | **56.6** Handheld, 48.6 Docked |
| **Newer engine**, 0.2.96 | Xperia, Handheld | 41.9 before, **56.6** after |
| **The rebuild**, 0.2.171 | Duo | 47.3, 40.5 and 38.0 before; 37.5 and 35.1 at first; **45.9 to 47.8** since 0.2.180 |
| | Thor | 51.7 to 54.1 on the builds to 0.2.128, 45.3 on 0.2.162; **52.3** after. No clear change |
| | Xperia | 53.6 before; 51.7 after, both short games. No clear change |
| **Drivers on the Duo** | Handheld, 0.2.136 to 0.2.138 | V39 without options **50.1**, but flickers. T30 36.9 to 47.4, noise blocks |
| **The graphics chip's first work sooner** | Duo, one game (0.2.211), on and off every 6 seconds | 49.8 with it, 49.7 without, over 31,000 frames: taken out |
| **Fast cores for the game's main thread** | Thor, 0.2.80 and 0.2.81 | 34.0 before, 31.8 after: taken back |
| **The last two passes left out** | Xperia, 0.2.147 | 55.3 in one minute, and black skin: taken out |

## Heat

- **Xperia:** in 18 minutes on 0.2.104 the frame rate went from 60 to 43 while the fast cores went from 2.84 to 1.25 GHz. A game of
  38 minutes on 0.2.151 had 54.2, 49.5, 45.3 and 44.3 in its quarters.
- **Thor:** no slowing of the processor in any game since 0.2.79, the longest 29 minutes.
- **Duo:** the processor stays at its top. In the 15 minutes on 0.2.182 Android reported no heat. On 0.2.211 it reported severe
  heat after 15 minutes, and in a longer game on 0.2.204 the step before switching off. The frame rate did not fall in either.

## Seen by eye

By the owner, on the devices:

| Seen | Build | State |
|---|---|---|
| Black faces, skin and hair without colour | to 0.2.29 and 1.0.23 | Fixed |
| Menus flicker (Duo) | to 0.2.104 | Fixed in 0.2.105 |
| Skin flickers black (Duo, T30) | to 0.2.120 | Fixed in 0.2.121 |
| Blocks of noise over portraits (Duo, T30) | to 0.2.143 | Gone with V39 since 0.2.144 |
| Black skin with the last two passes left out | 0.2.145 to 0.2.147 | That switch was taken out |
| White skin and blonde hair on the created player (Duo) | 0.2.176 | Fixed in 0.2.180 |
| A small grey spike at the catcher's knee | all | **Fixed** since 0.2.208 and 1.0.52: no spike in 33 recorded pitches |
| Hair looks wrong in the player editor's close-up | after 1.0.24 | Closed 2026-12-26: the owner no longer sees a fault. No change was made for it by itself |
| Sound off after a phone call | once | Not seen again |
| Real players with black skin | 1.0.22, once | Not seen again |

## Never tested

- Other devices, and other chips: Mali, Exynos, MediaTek, Tensor, and Snapdragons other than the two above
- The Thor in Handheld. Its only run stopped in the menus
- The Duo in Docked on the newest base
- The Xperia in Docked for longer than seven minutes, and a long game on the newest base
- A game to its end on the phone maker's own driver
- Frame generation in a game since the rebuild
- Effects prepared in the background, off since the black skin
- A whole game with the on-screen controls
- The online modes. They need the maker's servers, and aren't a goal
- Installing from an empty Windows PC to the running game in one go, and making a whole game with MLB The Show Setup
- A second year of the game in the app: only 26 has a profile
- An earlier version of the app put over a newer one

## How it is measured

- The app writes the frame rate, the graphics chip's work and the processor's speed to its log about every five seconds.
- **On the field** is from a minute after the game is entered to its last at-bat. Menus and loading aren't counted.
- **Slowest tenth** is the value that a tenth of those five-second steps lie below.
- **Graphics work** is the middle value of the time the chip is busy for a frame.
- **Crowd** says whether Crowd control hid it. **Docked** draws up to 1080p, **Handheld** up to 720p.
- "part" in the at-bats: the mode was changed during the game, so it has two rows.
- From 0.2.77 to 0.2.143 the test builds had a measuring tool on, which costs a little speed.
- One owner, three devices.

The table is made from the logs by `python3 scripts/play_numbers.py <folder with logs> --write`. The logs are private.

## Every game

Every game with at least three at-bats that a test build sent a log of. The two Xperia games on 0.2.163 had YouTube running beside
them, so they don't count as the game's own speed.

<!-- play_numbers.py: begin -->

### AYN Thor

| Build | Date | Driver | Mode | Crowd | At-bats | Minutes | fps, average | fps, slowest tenth | Graphics, ms | CPU, MHz at the end |
|---|---|---|---|---|---|---|---|---|---|---|
| 0.2.18 | 2026-11-19 | Gen8 V39 | Docked | Drawn | 9 | 7 | 35.6 | 31.3 | 18.6 | 2707 / 3187 |
| 0.2.20 | 2026-11-19 | Gen8 V39 | Docked | Drawn | 10 | 4 | 33.4 | 29.2 | 20.0 | 2707 / 3187 |
| 0.2.26 | 2026-11-19 | Gen8 V39 | Docked | Drawn | 5 | 4 | 32.8 | 28.0 | 18.7 | 2707 / 3187 |
| 0.2.30 | 2026-11-19 | Gen8 V39 | Docked | Drawn | 4 | 2 | 34.5 | 31.6 | 18.6 | 2707 / 3187 |
| 0.2.79 | 2026-11-24 | Gen8 V39 | Docked | Drawn | 32 | 19 | 34.0 | 29.6 | 18.6 | 2803 / 3187 |
| 0.2.80 | 2026-11-24 | Gen8 V39 | Docked | Drawn | 11 | 6 | 34.0 | 27.8 | 17.8 | 2803 / 3187 |
| 0.2.81 | 2026-11-24 | Gen8 V39 | Docked | Drawn | 8 | 5 | 31.8 | 28.7 | 19.1 | 2803 / 3187 |
| 0.2.84 | 2026-11-25 | Gen8 V39 | Docked | Drawn | 27 | 20 | 35.2 | 29.0 | 19.3 | 2803 / 3187 |
| 0.2.90 | 2026-11-25 | Gen8 V39 | Docked | Hidden | 10 | 5 | 51.7 | 44.4 | 13.8 | 2803 / 3187 |
| 0.2.92 | 2026-11-25 | Gen8 V39 | Docked | Hidden | 6 | 3 | 54.1 | 46.9 | 14.4 | 2803 / 3187 |
| 0.2.93 | 2026-11-25 | Gen8 V39 | Docked | Hidden | 22 | 15 | 53.0 | 46.4 | 14.9 | 2803 / 3187 |
| 0.2.111 | 2026-11-25 | Gen8 V39 | Docked | Hidden | 18 | 11 | 54.0 | 47.8 | 14.7 | 2803 / 3187 |
| 0.2.128 | 2026-11-26 | Gen8 V39 | Docked | Hidden | 5 | 2 | 52.1 | 43.9 | 16.1 | 2803 / 3187 |
| 0.2.162 | 2026-11-28 | Gen8 V39 | Docked | Hidden | 56 | 29 | 45.3 | 37.4 | 18.1 | 2803 / 3187 |
| 0.2.190 | 2026-12-24 | Gen8 V39 | Docked | Hidden | 22 | 11 | 52.3 | 45.5 | 15.5 | 2803 / 3187 |
| 0.2.204 | 2026-12-26 | Gen8 V39 | Docked | Hidden | 45 | 21 | 48.1 | 34.3 | 16.3 | 2803 / 3187 |
| 0.2.207 | 2026-12-26 | Gen8 V39 | Docked | Hidden | 25 | 14 | 52.7 | 46.8 | 14.4 | 2803 / 3187 |

### Retroid Pocket Duo

| Build | Date | Driver | Mode | Crowd | At-bats | Minutes | fps, average | fps, slowest tenth | Graphics, ms | CPU, MHz at the end |
|---|---|---|---|---|---|---|---|---|---|---|
| 0.2.83 | 2026-11-24 | Gen8 V39 | Docked | Drawn | 15 | 8 | 26.0 | 21.8 | 24.2 | 2400 / 2803 |
| 0.2.84 | 2026-11-25 | T30 | Docked | Drawn | 8 | 4 | 24.0 | 21.4 | 16.6 | 2400 / 2803 |
| 0.2.91 | 2026-11-25 | T30 | Docked | Hidden | 8 | 4 | 31.8 | 27.3 | 14.3 | 2400 / 2803 |
| 0.2.109 | 2026-11-25 | T30 | Docked | Hidden | part | 9 | 33.6 | 28.2 | 14.8 | 2400 / 2803 |
| 0.2.109 | 2026-11-25 | T30 | Handheld | Hidden | part | 7 | 43.5 | 35.7 | 10.3 | 2400 / 2803 |
| 0.2.113 | 2026-11-25 | T30 | Docked | Hidden | 3 | 2 | 32.9 | 27.6 | 15.9 | 2400 / 2803 |
| 0.2.115 | 2026-11-25 | T30 | Handheld | Hidden | 12 | 6 | 38.2 | 31.2 | 12.4 | 2400 / 2803 |
| 0.2.116 | 2026-11-25 | T30 | Handheld | Hidden | 6 | 2 | 47.4 | 43.1 | 10.2 | 2400 / 2803 |
| 0.2.116 | 2026-11-26 | T30 | Handheld | Hidden | 10 | 4 | 46.5 | 38.0 | 9.5 | 2400 / 2803 |
| 0.2.117 | 2026-11-26 | T30 | Handheld | Hidden | 32 | 17 | 43.9 | 36.4 | 11.1 | 2400 / 2803 |
| 0.2.117 | 2026-11-26 | T30 | Handheld | Hidden | 5 | 4 | 38.3 | 31.6 | 11.5 | 2400 / 2803 |
| 0.2.120 | 2026-11-26 | T30 | Handheld | Hidden | 25 | 14 | 45.0 | 38.2 | 10.5 | 2400 / 2803 |
| 0.2.122 | 2026-11-26 | T30 | Handheld | Hidden | 4 | 2 | 38.1 | 29.8 | 10.1 | 2400 / 2803 |
| 0.2.124 | 2026-11-26 | T30 | Handheld | Hidden | 8 | 6 | 44.2 | 39.3 | 10.7 | 2400 / 2803 |
| 0.2.125 | 2026-11-26 | T30 | Handheld | Hidden | 5 | 2 | 42.1 | 33.5 | 10.2 | 2400 / 2803 |
| 0.2.126 | 2026-11-26 | T30 | Handheld | Hidden | 5 | 2 | 39.0 | 30.6 | 11.5 | 2400 / 2803 |
| 0.2.131 | 2026-11-26 | T30 | Handheld | Hidden | 16 | 7 | 29.0 | 22.3 | 18.6 | 2400 / 2803 |
| 0.2.134 | 2026-11-26 | T30 | Handheld | Hidden | 5 | 2 | 37.5 | 29.9 | 11.8 | 2400 / 2803 |
| 0.2.136 | 2026-11-26 | T30 | Handheld | Hidden | 9 | 5 | 36.9 | 30.4 | 12.2 | 2400 / 2803 |
| 0.2.136 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 10 | 5 | 39.1 | 31.5 | 19.4 | 2400 / 2803 |
| 0.2.138 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 3 | 2 | 50.1 | 42.2 | 14.1 | 2400 / 2803 |
| 0.2.142 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 6 | 2 | 41.5 | 28.4 | 16.0 | 2400 / 2803 |
| 0.2.143 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 11 | 7 | 40.1 | 31.7 | 18.6 | 2400 / 2803 |
| 0.2.152 | 2026-11-27 | Gen8 V39 | Docked | Hidden | 22 | 15 | 28.2 | 21.9 | 27.4 | 2400 / 2803 |
| 0.2.165 | 2026-12-07 | Gen8 V39 | Handheld | Hidden | 54 | 24 | 47.3 | 39.7 | 17.1 | 2400 / 2803 |
| 0.2.165 | 2026-12-17 | Gen8 V39 | Handheld | Hidden | 56 | 27 | 38.0 | 26.8 | 19.6 | 2400 / 2803 |
| 0.2.165 | 2026-12-18 | Gen8 V39 | Handheld | Hidden | 13 | 6 | 40.5 | 35.7 | 18.5 | 2400 / 2803 |
| 0.2.171 | 2026-12-23 | Gen8 V39 | Handheld | Hidden | 10 | 5 | 37.5 | 32.9 | 19.3 | 2400 / 2803 |
| 0.2.174 | 2026-12-23 | Gen8 V39 | Handheld | Hidden | 21 | 11 | 35.1 | 29.8 | 20.7 | 2400 / 2803 |
| 0.2.180 | 2026-12-23 | Gen8 V39 | Handheld | Drawn | 22 | 12 | 35.4 | 31.3 | 18.5 | 2400 / 2803 |
| 0.2.180 | 2026-12-23 | Gen8 V39 | Handheld | Hidden | 16 | 7 | 45.9 | 39.4 | 17.4 | 2400 / 2803 |
| 0.2.182 | 2026-12-23 | Gen8 V39 | Handheld | Hidden | 31 | 15 | 47.0 | 41.1 | 17.2 | 2400 / 2803 |
| 0.2.184 | 2026-12-23 | Gen8 V39 | Handheld | Hidden | 10 | 4 | 46.0 | 38.0 | 17.2 | 2400 / 2803 |
| 0.2.184 | 2026-12-23 | Gen8 V39 | Handheld | Hidden | 11 | 3 | 47.8 | 40.5 | 17.2 | 2400 / 2803 |
| 0.2.204 | 2026-12-26 | Gen8 V39 | Handheld | Hidden | 21 | 12 | 46.4 | 36.8 | 16.1 | 2400 / 2803 |
| 0.2.204 | 2026-12-26 | Gen8 V39 | Handheld | Hidden | 7 | 2 | 46.5 | 41.1 | 17.0 | 2400 / 2803 |
| 0.2.211 | 2026-12-26 | Gen8 V39 | Handheld | Hidden | 27 | 13 | 49.5 | 43.0 | 16.4 | 2400 / 2803 |

### Sony Xperia 1 V

| Build | Date | Driver | Mode | Crowd | At-bats | Minutes | fps, average | fps, slowest tenth | Graphics, ms | CPU, MHz at the end |
|---|---|---|---|---|---|---|---|---|---|---|
| 0.2.75 | 2026-11-24 | Gen8 V39 | Docked | Drawn | 17 | 12 | 17.9 | 14.3 | 41.6 | 2054 / 2342 |
| 0.2.80 | 2026-11-24 | Gen8 V39 | Docked | Drawn | 11 | 10 | 19.7 | 16.0 | 38.1 | 2592 / 2841 |
| 0.2.90 | 2026-11-25 | Gen8 V39 | Docked | Hidden | part | 7 | 32.2 | 25.7 | 24.0 | 2054 / 2342 |
| 0.2.91 | 2026-11-25 | Gen8 V39 | Handheld | Hidden | 7 | 4 | 41.9 | 32.4 | 18.4 | 2054 / 2342 |
| 0.2.98 | 2026-11-25 | Gen8 V39 | Docked | Hidden | part | 2 | 48.6 | 43.4 | 14.4 | 1785 / 2092 |
| 0.2.98 | 2026-11-25 | Gen8 V39 | Handheld | Hidden | part | 6 | 56.6 | 51.9 | 12.1 | 2054 / 2342 |
| 0.2.104 | 2026-11-25 | Gen8 V39 | Handheld | Hidden | 29 | 18 | 51.3 | 42.5 | 13.5 | 1171 / 1248 |
| 0.2.138 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 7 | 3 | 48.1 | 39.5 | 12.7 | 1651 / 1977 |
| 0.2.147 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 3 | 1 | 55.3 | 51.6 | 13.9 | 2803 / 3187 |
| 0.2.151 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 6 | 4 | 54.4 | 47.3 | 14.0 | 2707 / 2956 |
| 0.2.151 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 4 | 1 | 53.7 | 49.6 | 14.2 | 2592 / 2841 |
| 0.2.151 | 2026-11-26 | Gen8 V39 | Handheld | Hidden | 68 | 38 | 48.2 | 38.7 | 13.0 | 1171 / 1248 |
| 0.2.152 | 2026-11-27 | Gen8 V39 | Handheld | Hidden | 15 | 6 | 56.3 | 51.4 | 13.2 | 2592 / 2841 |
| 0.2.152 | 2026-11-27 | Gen8 V39 | Handheld | Hidden | 16 | 10 | 56.5 | 52.0 | 12.6 | 2054 / 2342 |
| 0.2.163 | 2026-11-28 | Gen8 V39 | Handheld | Hidden | 71 | 47 | 38.8 | 26.9 | 16.3 | 1171 / 1248 |
| 0.2.163 | 2026-11-29 | Gen8 V39 | Handheld | Hidden | 83 | 52 | 41.0 | 33.0 | 16.2 | 940 / 864 |
| 0.2.165 | 2026-12-05 | Gen8 V39 | Handheld | Hidden | 14 | 8 | 53.6 | 46.6 | 12.7 | 1651 / 1977 |
| 0.2.196 | 2026-12-24 | Gen8 V39 | Handheld | Hidden | 8 | 4 | 51.7 | 45.6 | 12.5 | 1401 / 1708 |

<!-- play_numbers.py: end -->
