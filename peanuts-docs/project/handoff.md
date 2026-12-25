# Hand-off: Sunflower Seeds Native

For whoever goes on with this project, a person or a new chat. It says where things stand, how the owner wants to work,
and what was tried without success. Facts about the game itself are in its
[note](../../games/0100AA7024094000/README.md); this page links to them.

## State on 2026-12-26

| | |
|---|---|
| **Official app** | `sunflower-v1.0.50`, branch `main`. Same code as test build 0.2.204, with the pants-under-gear choice added |
| **Test app** | 0.2.205, branch `mlb-the-show-26` |
| **Works** | Menus, exhibitions, Road to the Show, the player editor, on three devices |
| **Waits for a test** | The catcher's knee: side panel › **Display** › **Pants under gear**. It starts on New in the test app and on Original in the official app, where he plays most: when the spike shows, he picks New |
| **Base** | Peanuts Native `dev` of 2026-12-22 (`d90eb7bf5`). `engine/` is at 2026-12-25 (`4c2f71a9b`), without the reuse change of #2080 |

## The owner and his rules

The owner is [@henroids](https://github.com/henroids). He isn't a programmer: he decides, plays the builds on his devices
and sends logs and screenshots. The assistant writes the code, commits and builds.

- **Plain words, short.** No file names, code terms or jargon in messages to him.
- **Exact steps** for every setting: which page, which row, what to tap.
- **The test app first.** The official app changes only when he says so.
- **Every upload has a changelog.** The first line of the commit is the "What's new" text in the app.
- **No picture quality traded for speed** without his OK. A fix that helps one device and hurts another goes on that
  device only.
- **Frame rates come from the logs.** He isn't asked to write them down.
- **A new look is shown as a mock-up first,** with a choice of two.
- **The app's own design everywhere:** the scoreboard look with bulb icons, and no peanuts in names, icons or texts.
- **Clean code and current docs** with every change: remove what isn't used, and check every place that mentions a thing.
- **Only his GitHub name** in the repository. No real name, address or device serial.
- **Easy on GitHub.** His account was suspended on 2026-12-24 by an automatic check and cleared the same day. Group
  changes, upload once, and look at a running build once or twice.
- **Logs go up only when he presses a button.**

Rules for keys and game files are in [AGENTS.md](../../AGENTS.md#rules).

## Devices

| Device | Driver | What limits it |
|---|---|---|
| AYN Thor (Adreno 740), two screens | Turnip Gen8 V39 | The game's main thread |
| Sony Xperia 1 V (Adreno 740) | Turnip Gen8 V39 | Heat, after about a quarter of an hour |
| Retroid Pocket Duo (Adreno 722), two screens | Turnip Gen8 V39 with the options the app sets | The graphics chip |

Every game and build: [test results](test-results.md) and [build history](build-history.md). New logs go into the table with
`python3 scripts/play_numbers.py <folder with logs> --write`. Settings for each device:
[Recommended setup](../../README.md#recommended-setup).

## How a build gets to him

0. Add the build's row to [build-history.md](build-history.md): the number after the newest release. Without it the build stops. Afterwards
   put the result in, also when it didn't help.
1. A push to `mlb-the-show-26` that touches the app, the engine, the packer or the game's profile starts `test-apk.yml`. It
   takes about ten minutes and publishes `v0.2.N`. Don't start it by hand as well.
2. The test app finds the release and shows its notes.
3. He plays, and sends the log with **Settings** › **Help** › **Send new logs** or **Stop and send the log**. It arrives in his
   private log repository. Logs never go into this one.
4. `main` builds the official app the same way (`release-apk.yml`), from a test build he has played.

Both apps are signed with his key, which is a secret of the repository. Its certificate must stay the same, or an update
can't be installed over the old app. Never tell him to uninstall first: that can delete saves.

## Measuring

- Compare inside one session with a live switch where possible. Two games differ too much for a gain of a few percent.
- On the Xperia, compare the same minutes of a long game.
- Note device, driver, mode, Crowd control and temperature with each number. A video in the background spoils a run.
- The lines to read are `pace`, `[nvn] timing` and `longframe`. The test app has no measuring tools on by itself.
- The Duo runs at 60 Hz while playing because the app asks for it: 120 Hz cost speed there.

## Tried without success

| Tried | Result |
|---|---|
| The fastest core for the game's main thread | Slower on the Thor |
| Skipping the last two passes over the picture | Black skin: they are part of the skin's shading |
| Bilinear in place of SGSR 1 as the upscaler | No difference |
| Frame generation | He doesn't want it: the game already runs near 60 |
| Reading the player models' packed values as whole numbers, against the knee spike | The created player lost his skin and hair colours. Taken back |
| Sharing one copy between bindings of the same range, against the knee spike | No change to the spike |
| Drivers on the Duo: T23, T26, T30, Turnip Duo v5.1 | Don't start, noise blocks, or flicker |

More, with builds and numbers: the [build history](build-history.md).

## Open work, in order

1. **The catcher's knee and the clothing step.** The game has a compute step that moves the pants out from behind the gear
   (`e0818838838d85df`). It remembers the distance of a triangle it has refused, and that can shut out the right one.
   `vka_spv_gear_push` in `vka_spvpatch.c` changes that and leaves pairs that can't count early. On made-up data with two layers
   of gear, the game's step left up to about a tenth of the points where they were, and the changed one moved them. Whether that is the spike is not known until it is seen on a device. If **New** helps, it becomes
   the default in both apps, and the test row goes. If not, take all of it out.
2. **The wait for the graphics chip.** The main thread asks again and again whether the chip is done. Measure it with Crowd
   control on before changing anything.
3. **A full game on the Xperia** on the newer base.
4. **Hair in the player editor's close-up.** Needs a screenshot and the style's name.
5. **Background pipelines** on again for this game, after a look at the skin.
6. **Sound off after a phone call,** and **black skin of real players once.** Each seen once. Wait for a log.
7. **Never tested:** the list in the [test results](test-results.md#never-tested).
