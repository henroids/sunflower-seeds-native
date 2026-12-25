# How MLB The Show 26 runs here, and why it is fast

A short tour of this port: what happens on the PC, what happens on the device, what this game needed, and how to read its log. The
engine is Peanuts Native's; its own pages are linked where they say more. Numbers are in the [test results](test-results.md).

- [No emulator](#no-emulator)
- [On the PC, once](#on-the-pc-once)
- [On the device, every frame](#on-the-device-every-frame)
- [What this game needed](#what-this-game-needed)
- [Why it is fast](#why-it-is-fast)
- [What did not help](#what-did-not-help)
- [What the log says](#what-the-log-says)

## No emulator

An emulator imitates the console's processor. That isn't needed here: the Switch and an Android device have the same kind of
processor, so the game's own program runs directly. Two things have to be replaced: the console's system, which the app answers in its
place, and the console's graphics chip, whose orders the app translates for the chip in the device.

## On the PC, once

| Step | What it does |
|---|---|
| Convert | Base game and update become one file, the `.nup` |
| Rewrite | The few places in the program that only a Switch allows are changed. The rest stays as it is |
| Translate effects | The game's programs for the graphics chip (shaders) are translated for Vulkan, about 3,400 in all |

The result is tied to one version of the game, because the changes sit at fixed places. More: [ARCHITECTURE.md](ARCHITECTURE.md).

## On the device, every frame

1. **The game's main thread** plays the game and writes down what is to be drawn. It is the busiest thread.
2. **The replay thread** reads that list and records it for the device's graphics chip, in several parts, so that the chip can start
   before the list is complete.
3. **The graphics chip** draws. For players it first bends the models (skinning), pushes cloth out from behind gear, and moves hair.
4. **The present** scales the picture to the screen.

If one of the first three takes longer than 16.7 thousandths of a second, the game falls below 60 frames a second.

## What this game needed

| What was wrong | Why | Since |
|---|---|---|
| It stopped at the start | It takes more memory for itself than the usual setting allows | The first builds |
| Long spikes and black faces | Bent models are stored at addresses the graphics chip can't use directly. They go through a copy | Before 0.2.30 |
| Black skin, hair without colour | The game draws into memory through one picture and reads it through another. [The whole story](../mlb-the-show-26-skin-and-hair.md) | 0.2.20 to 1.0.24 |
| Flicker in the menus | The game uses a picture number past the end of the table | 0.2.105 |
| Flicker and noise on the Duo | The driver. The app sets three options for it | 0.2.144 |
| No sound beside a video | Android gives the sound to one app. The game now shares it | 0.2.162 |

Each with its details: the game's [note](../../games/0100AA7024094000/README.md#found-on-this-game).

## Why it is fast

- **The program runs directly,** without an emulator between.
- **The effects are translated ahead of time** and prepared for the driver before the game starts, so they don't stop the game later.
- **Crowd control** leaves out the crowd. It is about a third of what is drawn on the field.
- **The chip starts early.** Each frame goes out in about five parts.
- **The chip's clock is held up** on the Snapdragon 8 Gen 2, where Android would lower it too soon.
- **60 Hz while playing.** At 120 Hz the Duo was slower and warmer.

What is left: the main thread waits for the graphics chip by asking again and again, and that costs work and heat.

## What did not help

Kept in the [build history](build-history.md), with the number of each build: the fastest core for the main thread, leaving out the last
two passes, full waits after every step, pictures without compression, and most of the Duo's driver options.

## What the log says

| Line | What it means |
|---|---|
| `[nxlaunch] build` and `device` | The app's version, the device and its Android |
| `[readiness]` | The driver in use, the graphics chip and the memory |
| `Crowd control on` or `off` | What the game started with |
| `WindowCrop 0,0 1920x1080` or `1280x720` | Docked or Handheld. It can change during a game |
| `GAME ENTERED` | A game on the field begins |
| `pace up to frame` | Every five seconds: frames a second, the chip's work (`GPU busy`), the replay thread's work (`replay recording`), the screen's rate (`panel`), the heat (`thermal`, 0 is none), and the processor's speed now and allowed (`CPU MHz`) |
| `[nvn] timing up to frame` | The same over 300 frames, with the slowest of them |
| `longframe` | One frame that took long, and where the time went |
| `recorded an at bat` | An at-bat ended |
| `[RED]` | Something is wrong or missing. Search for it in the [symptom index](../agents/symptoms.md) |

One `[RED]` line is normal: `GetAudioOutChannelCount ... before it was opened`. The game asks about the voice chat's sound before it opens
it, and the app answers as the console does.
