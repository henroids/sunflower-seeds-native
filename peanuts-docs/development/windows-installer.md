# A double-click installer for Windows

How MLB The Show Setup is built, and how to make one like it for another project. It is one file a person downloads and
double-clicks: a window in the app's own look asks for their files, does the PC's part, and opens the finished folder. The
second half is written so that it can be handed to another project's chat as it is.

## How this one is made

| File | What it is |
|---|---|
| [`MLB-The-Show-Setup.cmd`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/MLB-The-Show-Setup.cmd) | The one file people get. Built, never edited |
| [`scripts/installer/window.ps1`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/scripts/installer/window.ps1) | What the window does |
| [`scripts/installer/window.xaml`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/scripts/installer/window.xaml), `question.xaml` | How the window and its question look |
| [`scripts/installer/make-game-files.sh`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/scripts/installer/make-game-files.sh) | The work itself. It runs in Ubuntu inside Windows (WSL) |
| [`scripts/installer/drivers.tsv`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/scripts/installer/drivers.tsv) | The recommended GPU drivers: file, fingerprint, address, devices |
| [`tests/installer_ubuntu.sh`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/tests/installer_ubuntu.sh) | Runs the Ubuntu part to the end and checks that the finished folder is complete |
| `scripts/installer/art/` | The app's fonts, cut down to the letters used, and its logo |
| [`scripts/build_installer.py`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/scripts/build_installer.py) | Puts them into the one file. `--check` fails when it is out of date |
| [`tests/installer_windows.ps1`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/tests/installer_windows.ps1) | Runs it on a real Windows and draws every state of the window |
| [`.github/workflows/installer.yml`](https://github.com/henroids/sunflower-seeds-native/blob/mlb-the-show-26/.github/workflows/installer.yml) | Starts that check on GitHub with every change |

After a change: `python3 scripts/build_installer.py`, then upload. The check's pictures come out of its log with
`gh run view <id> --log > run.log` and `python3 scripts/build_installer.py --pictures run.log <folder>`.

**What was checked:** the window on GitHub's Windows machine (Windows PowerShell 5.1) with a stand-in for WSL, and the Ubuntu
script with the real downloads of the app and the driver and a stand-in for the builder, 2026-12-26. A whole game made on a person's PC is still to come.

## Making one for another project

Read the files above first and start from copies of them: they are public. Then settle these for the project:

| Question | MLB The Show's answer |
|---|---|
| Which steps in the install guide does a person type on the PC? | Three: get the tools, check the files, make the game files |
| Which files do they bring? | Game, update (may be missing), keys, firmware |
| What comes out, and where does it go? | One folder with everything the device needs, copied as it is |
| What else does the device need? | The app, the recommended GPU driver, the keys and the firmware |
| Does it need Ubuntu? | Yes, the builder runs on Linux. Leave WSL out when every tool runs on Windows |
| What must be refused, and in which words? | Another update: "This update isn't supported. The app needs update 1.0.19." |

A project whose app needs nothing made on the PC needs no installer. Say so instead of building one.

### 1. Show the look first

- Draw two mock-ups at the window's real size, with the app's real fonts, colours and logo, and let the owner choose. Build
  only the chosen one.
- Take the look from that project's own app, not from this one.
- What the window needs: a big line that says what happens now, a cell for each file with the name of the one picked (a long
  name loses its middle, and pointing at it shows the whole path), a row of steps with a percentage, one
  main button, a button that opens the result, and a small log. The logo is a progress bar as well: dim,
  and lit from the bottom as far as the whole job is, as on the app's loading screen. It never goes back when a step counts from 0 again.

### 2. Name it after the app

- The file and the window carry the name of the app or the series, without a year, version or game edition:
  `MLB-The-Show-Setup.cmd`, "MLB The Show Setup".
- Whatever belongs to one year or edition keeps it, and gets a folder of its own: `Sunflower Roms/MLB The Show 26`. Read that
  name from the file the person picked. Never write it into the script.
- The same goes for the app: no title ID or year in shared code. What a game supports lives in its own profile.

### 3. Build it

- **One file.** A few batch lines on top start the PowerShell that comes with Windows, which reads the rest of the same
  file. Fonts and pictures are inside as text. Windows line ends (CR LF).
- **Nothing to install first.** Only what Windows has: PowerShell 5.1 and WPF.
- **The work runs beside the window,** so that it stays alive. The work prints short marker lines (`##STEP 1`, `##STOP <why>`,
  `##DONE <folder>`), and the window turns them into steps, reasons and buttons. Everything else goes to the log.
- **Stopping is safe.** "Stop for now" ends every tool that was started, and the next run goes on with what is finished.
- **One folder with everything.** The person copies one folder and needs nothing else. The game's files lie as the app expects
  them, and beside them the newest official app, the recommended driver, copies of the keys and firmware, and a short
  `Read me first.txt`. The window says that this folder is never to be shared.
  - Take the app from the project's own newest official release. Pick it by its tag, because GitHub's "latest" can be a test
    build.
  - Take each driver from its maker's release, with the address and the SHA-256 in a list in the repository. A file with
    another fingerprint isn't used. The list is read from the repository each time, so installers already downloaded get a
    new recommendation too.
  - Take the driver's exact file from the logs of the tested devices: "Patched" and other variants are other drivers.
  - Put the installer itself on the newest official release, beside the app, and again whenever it changes (`publish` in
    `installer.yml`, and `release-apk.yml`). Make test releases with `--latest=false`, or the link to the latest one leads to a test build.
  - What can't be downloaded doesn't stop the work. The window names what is missing.
- **Ask what happens to private files.** Before the start a small window asks for each, the keys and the firmware: **Copy** (the
  one chosen at first), **Move** or **Leave out**. The answer is remembered and shown again the next time.
  - Move is never a plain move. The file is copied to a place that is kept, compared with the original, and put into the
    folder from there. The original goes to the Recycle Bin only when the whole run has ended well.
  - From a folder a person points at, take and remove only the files that belong there (`.nca`). It can be their Downloads.
  - The next run starts from the kept file. Test that it doesn't clean away the only copy.
- **Show what it does with the files.** Merging the game and its update into one file is a step with its own name.
- **Deleting a person's files is a choice, off by default.** It asks once more, and happens only when all of this is true: the box
  is ticked, the run ended well, and the finished file was read whole again and passed. Then only the picked files go, to
  the Recycle Bin. The finished file takes their place in the window, so that the next run doesn't miss them.
- **Otherwise the files a person picks are only read.** Nothing is uploaded, and no page or message says where to get games or keys.
- **A PC without Ubuntu is the normal first case.** The window looks for it when it opens. If it is missing, both the main
  button and the Ubuntu cell install it: `wsl --install -d Ubuntu-24.04`, with Windows' own permission question. Say in the
  window that a restart follows, and that a black window may ask for a user name and a password.
- **Say plainly when that fails:** permission refused, Windows too old (no `wsl.exe`), no internet, or virtualization off in
  the PC's BIOS (`0x80370102`).

### 4. What went wrong here, so it doesn't again

| Trap | What to do |
|---|---|
| File names with brackets, spaces, `&` or `'` break on the way into Ubuntu | Write the picked paths into a file and let the Ubuntu script read them. Start both in the same folder |
| `Start-Process -WorkingDirectory` reads `[ ]` in a folder's name as a pattern | Use `System.Diagnostics.ProcessStartInfo` |
| PowerShell doesn't tell capitals apart: `$Job` and `$script:job` were one variable | Different words, not different capitals |
| `$table.Keys` gives the entry named "Keys", if there is one. It caught us twice | `$table['Keys']`, or another name, and never loop over `.Keys` |
| WPF refuses a font made with `New-Object` and put into the window's resources | Hand over `$font.PSObject.BaseObject` |
| `wsl.exe -l -q` answers in UTF-16 | Take out the zero bytes before comparing |
| Set-Content adds a mark at the start of a UTF-8 file | `[IO.File]::WriteAllLines` |
| The art's order in the file differed between Windows and Linux | Sort by the name's text, not by the path |
| A cleanup such as `rm -rf "$folder"/*` deletes far too much when the name is empty | `"${folder:?}"`, which stops instead |
| Counting lines flood the log | A new count takes the place of the last one |

### 5. Check it on a real Windows

A stand-in on Linux missed three of the faults above. GitHub's Windows machines found them:

- Copy the workflow and the test. The test runs the window's own code, with a small stand-in for `wsl.exe` that prints a real
  run's lines, and presses the buttons: nothing chosen, ready, at work, stopped, done, refused. For the deletion and for moving it
  tries every case in which the files must stay.
- It starts the file as a double-click does, from a folder with a difficult name, and waits for the window.
- Look at every picture it draws. Use a side branch while trying, named `installer-check`, and delete it afterwards, so that the
  main history gets one upload. Keep the workflow's `continue-on-error` line for such branches: every failed trial sends the
  owner a mail otherwise. Read the result from the log.
- Test the Ubuntu script by itself too: a run to the end, a refused file, an unknown game, and a stop halfway.

### 6. Update the repository in the same upload

- **The installer:** the `.cmd` in the top folder, where people see it, its sources in `scripts/installer/`, the check and its
  workflow. The built file must match its sources.
- **The front page (README):**
  - **Report a problem** near the top, right after the install tip: a link that opens a new report, what to put in it, and
    what never to attach (games, keys, firmware, made files). Move the old section, don't keep two, and correct links to it.
  - **Install** is four short steps: on the PC, on the device, the driver, play. The first one has a link that
    downloads the installer (`releases/latest/download/<file>`) and what it does in one sentence, with a link to the manual way. No picture here.
  - A **Supported games** table: edition, title ID, version. The texts around it name the series.
- **The folder's contents** as a small table in the install guide, and the steps on the device that take each part from it.
- **The install guide:** one step, "Make the game files", with two parts: **The easy way: the Windows installer** and **The manual way**.
  The easy way has the window's picture, the download button, the Windows warning, and then small tables: what each box
  wants, what the big button says, what each step does, what is in the folder, and what each choice for private files
  does. Add the installer's messages to the troubleshooting table, and correct the step numbers and links.
- **Every project's pages look alike.** Models: the front pages and install guides of
  [Black Mesa Tennis](https://github.com/henroids/black-mesa-tennis#installing) and
  [Sunflower Seeds Native](https://github.com/henroids/sunflower-seeds-native#install).
- **The report forms** (`.github/ISSUE_TEMPLATE`): ask for the game and its version, without one edition in the text.
- **The project's notes:** the build history (one row, what changed), the hand-off page (how to change the installer, what is
  untested), the list of things never tested, and this guide linked from the index of its folder.
- **Search the whole repository** for the old file name, the old page name and the year, and correct every mention.
- **The rules every upload keeps:** clean code without leftovers, the first line of the commit is the text of "What's new",
  the test branch first and the official one only when the owner says so, everything in one upload, one look at the build
  when it should be done, and no real names, keys, game files or logs in the repository.

### 7. Tell the owner

In plain words: where the file is, the four or five things to click, how long it takes, and what was not tried yet. Send the
`.cmd` in the chat as well.
