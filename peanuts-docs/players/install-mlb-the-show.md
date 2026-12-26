# Installing Sunflower Seeds Native, step by step

From nothing to a running game, for anyone with their own copy of MLB The Show for the Nintendo Switch.
The app is made for any year of the game. Today it runs 26.
You don't need to be a programmer: on the PC you use a small installer, or copy a few lines into a window, and wait.
Plan an evening for the first time. Most of it is the PC working by itself.

**The app comes without the game.** No game code, keys or firmware are in this repository or in the app, and there are
no links to any. You bring your own, and your PC makes the rest from it, for your own device.

- [How it fits together](#how-it-fits-together)
- [1. What you need](#1-what-you-need)
- [2. Make the game files](#2-make-the-game-files)
- [3. Copy the files to your device](#3-copy-the-files-to-your-device)
- [4. Set up the app](#4-set-up-the-app)
- [5. The first game](#5-the-first-game)
- [Updating](#updating)
- [Settings to start with](#settings-to-start-with)
- [When something goes wrong](#when-something-goes-wrong)
- [Removing it](#removing-it)

## How it fits together

| Part | What it is | Where it comes from |
|---|---|---|
| **The app**, `sunflower-seeds-<version>.apk` | Menu, settings, engine. No game in it | [Releases](https://github.com/henroids/sunflower-seeds-native/releases), tags `sunflower-v1.0.N` |
| **The game file**, one `.nup` | The game with its update, unlocked with your keys | **Your PC makes it** from your game and update files |
| **The pack**, the folder `android-pack` | The game's program and graphics effects, translated for Android | **Your PC makes it** from the `.nup` |
| **Keys and firmware** | `prod.keys`, and the console's firmware for its fonts | Your own Switch |
| **The driver**, a `.zip` | Makes the graphics chip work with this game | The makers of the Turnip drivers |

> [!WARNING]
> Never share the `.nup`, the pack, your keys or your firmware. They are made from your copy of the game and your
> console.

## 1. What you need

### The game: exactly this version

| | Needed | Doesn't work |
|---|---|---|
| **Game** | MLB The Show 26 for the Nintendo Switch, title ID `0100AA7024094000` | Any other year, or another console's version |
| **Update** | **1.0.19** (the tools call it version `1245184`) | No update, or another one |
| **Kind of file** | `.nsp`, `.xci`, `.nsz` or `.xcz`, from your own console. Base game and update as two files, or merged into one | An update without its base game |
| **Keys** | `prod.keys` from the same console | Keys older than the game's update |
| **Firmware** | The firmware of the same console, as a folder or a `.zip` | A firmware of another version than the keys |

- **Why so strict:** the app changes the game's program at fixed places. In another version these places are somewhere
  else, so the PC stops and says which version it supports.

### The device

| | |
|---|---|
| **Android** | 13 or newer, 64-bit ARM |
| **Graphics chip** | Adreno (Snapdragon) with Vulkan 1.3. Tested on Adreno 740 and 722. Others were not tried |
| **Memory** | The smallest device tested has 8 GB |
| **Free space** | The size of the `.nup` and the pack together. Look at both on your PC before you copy: the exact sizes were not written down |
| **Controls** | Built-in, or a controller. On-screen controls appear when you touch the screen |

It was tried on three devices: see [Tested devices](../../README.md#tested-devices).

### The PC, only to make the game files

| | |
|---|---|
| **System** | Windows 10 or 11 with Ubuntu 24.04 inside it (WSL), or Ubuntu 24.04 itself |
| **Processor** | 64-bit from Intel or AMD |
| **Free space** | Three times the size of your game files is safe. The tools themselves take about 2 GB |
| **Internet** | For the tools |

The setup of the tools by hand was run on an empty Ubuntu 24.04 on 2026-12-25. The way from an empty Windows PC to the
running game wasn't run in one go since then.

### The driver

Get the package for your chip and don't unpack the `.zip`. The app can also download it for you
([step 4](#4-set-up-the-app)).

| Device | Driver used in the tests |
|---|---|
| AYN Thor, Sony Xperia 1 V (Adreno 740) | **Turnip Gen8 V39** |
| Retroid Pocket Duo (Adreno 722) | **Turnip Gen8 V39** |

## 2. Make the game files

There are two ways. **Take the Windows installer:** it also gets the app and the driver, and puts everything for your device into one folder.
The manual way is for you if you like typing commands or use Ubuntu without Windows.

### The easy way: the Windows installer

![MLB The Show Setup, ready to start](../images/mlb-the-show-setup.png)

1. **Download it.** Click [MLB-The-Show-Setup.cmd](https://github.com/henroids/sunflower-seeds-native/releases/latest/download/MLB-The-Show-Setup.cmd). It is one small file, and it is also in
   the [newest release](https://github.com/henroids/sunflower-seeds-native/releases/latest), under **Assets**. If your browser warns about it, choose to keep it.
2. **Double-click it.** Does Windows say that it protected your PC? Click **More info**, then **Run anyway**: that comes up for files from the
   internet without a paid signature. A small text window opens, and then the installer. Leave both open.
3. **Choose your files.** Click a box and pick the file. The box then shows its name; point at it to see where the file is.

   | The box | What to pick |
   |---|---|
   | **Game** | Your game's file |
   | **Update** | The update's file. Leave it empty if the game's file already holds the update |
   | **prod.keys** | Your keys |
   | **Firmware** | Its `.zip`, or any one file in its folder. Without it you add the firmware on the device |
4. **Follow the big green button:**

   | The button says | What to do |
   |---|---|
   | **Install Ubuntu** | Only if you don't have it. Press it and say **Yes**. Restart Windows if it asks. Ubuntu may want a new **user name** (small letters, no spaces) and a **password**; nothing shows while you type the password, and that is normal. Then open the installer again |
   | **Make the game files** | Press it, answer [the question about your keys and firmware](#your-keys-and-firmware-in-the-folder), and leave the window open and the PC awake. The first time takes long |
   | **Stop for now** | Only if you want to go on another day: finished steps are skipped |
5. **Click Open the files** when it says **Done**. Everything is in the folder **Sunflower Roms**.

While it works, the seed lights up from the bottom with the whole job, and the row of steps shows how far each one is:

| Step | What happens |
|---|---|
| **Tools** | Installs what it needs in Ubuntu and downloads this project |
| **Merge** | Makes one `.nup` from the game and its update, and checks it |
| **Pack** | Translates the game's program and reads its graphics |
| **Graphics** | Prepares the graphics effects. The long one |
| **Finish** | Puts the folder for your device together, and downloads the app and the driver for it |

**What is in the folder `Sunflower Roms`:**

| File | What it is |
|---|---|
| `MLB The Show 26` | Your game: the `.nup`, its picture and the pack. Each year gets a folder of its own |
| `sunflower-seeds-<version>.apk` | The app, from [Releases](https://github.com/henroids/sunflower-seeds-native/releases) |
| `GPU driver` | The recommended driver, Turnip Gen8 V39, from [its maker](https://github.com/StevenMXZ/Adreno-Tools-Drivers/releases/tag/v39) |
| `Keys and firmware` | Your `prod.keys` and firmware, if you wanted them there, see below |
| `Read me first.txt` | The next steps, in short |

Something missing, for example without internet? Then the installer says *Not in it*, and what it is.

#### Your keys and firmware in the folder

After you press **Make the game files**, the installer asks what should happen with your keys and with your firmware:

| Choice | What it does |
|---|---|
| **Copy** | The best choice for most. Your own files stay where they are |
| **Move** | Your own files go to the Recycle Bin, only after the new ones were compared with them and everything is done. One copy is kept in Ubuntu for the next time |
| **Leave out** | You add them on your device yourself |

#### Your game and update files afterwards

They stay where they are. To free space, tick **When the new .nup is checked, put my game and update files in the Recycle Bin** before you start.

- They go only after everything is done and the finished `.nup` was read whole and passed its check. Otherwise they stay.
- Windows deletes files that are too big for the Recycle Bin at once. Keep a copy first if these are your only ones.
- The installer goes on with the finished `.nup` the next time. You can also pick a `.nup` as **Game** yourself.

> [!NOTE]
> The installer is checked on Windows with every change, but nobody has made a whole game with it yet. If it stops,
> [tell us](../../README.md#report-a-problem) what it says, and take the manual way meanwhile.

### The manual way

What the installer does, line by line.

#### A. Get the PC ready

**On Ubuntu 24.04** start at number 5. **On Windows**, install Ubuntu inside Windows, once:

1. Click **Start**, type `powershell`, right-click **Windows PowerShell** and choose **Run as administrator**. Say
   **Yes**.
2. Copy this line, paste it with a right click, and press Enter:
   ```powershell
   wsl --install -d Ubuntu-24.04
   ```
3. Restart the PC when it asks for it.
4. Open **Ubuntu 24.04** from the Start menu. The first time it asks for a new **user name** (small letters, no spaces)
   and a **password**. While you type the password nothing shows. That is normal.

You now have a window that ends in `$`. All lines below go in there: copy, right click to paste, Enter.

5. **Install the basic tools.** It asks for your Ubuntu password once.
   ```sh
   sudo apt-get update && sudo apt-get install -y git cmake gcc g++ zlib1g-dev curl
   ```
6. **Get the project.** This makes a folder `sunflower-seeds-native`.
   ```sh
   cd ~ && git clone https://github.com/henroids/sunflower-seeds-native && cd sunflower-seeds-native
   ```
7. **Get the packer's own tools.** They go into one folder, `peanuts-env`, and change nothing else on the PC.
   ```sh
   curl -L -o ~/micromamba https://github.com/mamba-org/micromamba-releases/releases/latest/download/micromamba-linux-64
   chmod +x ~/micromamba && ~/micromamba create -y -p ~/peanuts-env -f packer/environment.yml
   ```
8. **Check it.** This line has to answer `Python 3.14` and a number:
   ```sh
   ~/peanuts-env/bin/python --version
   ```

#### B. Check your game files

Not required, as the PC checks them again later. But it saves you waiting for nothing.

1. Build the small converter, once. It ends in `Built target nximport_cli`.
   ```sh
   cmake -S engine/peanuts/import -B .build/nximport -DCMAKE_BUILD_TYPE=Release
   cmake --build .build/nximport --target nximport_cli
   ```
2. Ask it what is in your files, with your own paths in quotation marks:
   ```sh
   .build/nximport/nximport_cli --keys "/mnt/c/Switch/prod.keys" probe "/mnt/c/Switch/MLB26.nsp" "/mnt/c/Switch/MLB26-update.nsp"
   ```

Ubuntu writes Windows paths another way: `C:\` becomes `/mnt/c/`, and every `\` becomes `/`.

| In Windows | In Ubuntu |
|---|---|
| `C:\Switch\MLB26.nsp` | `"/mnt/c/Switch/MLB26.nsp"` |
| `D:\Games\MLB The Show 26.xci` | `"/mnt/d/Games/MLB The Show 26.xci"` |
| `C:\Users\Sam\Downloads\prod.keys` | `"/mnt/c/Users/Sam/Downloads/prod.keys"` |

| It has to say | For |
|---|---|
| `kind base` with `0100AA7024094000` | the game |
| `kind update` with `version 1245184` | the update, 1.0.19 |

**Another version number?** Then it is another update, and part C refuses it.

#### C. Make the game files

1. **Make a folder for the result.** Use your PC's own drive, not a memory card.
   ```sh
   mkdir -p ~/"MLB The Show 26"
   ```
2. **Start it** with your own paths, in quotation marks:
   ```sh
   PEANUTS_PYTHON=~/peanuts-env/bin/python scripts/peanuts-build.sh "/mnt/c/Switch/MLB26.nsp" "/mnt/c/Switch/MLB26-update.nsp" --keys "/mnt/c/Switch/prod.keys" --nup ~/"MLB The Show 26"
   ```
3. **Let it work.** The longest part is the graphics effects. How long it takes depends on the PC and was not measured.
   Keep the window open and the PC awake. If you have to stop, press Ctrl and C. The same line started again uses what
   is finished.

You see these lines go by:

| Line | What happens |
|---|---|
| `building the importer` | Makes the converter, the first time only |
| `probing 2 file(s)` | Looks into your files, and lists the base game and the update |
| `importing into ...` | Makes the `.nup` from both |
| `stage: reading the game's code` and `rewriting` | Translates the game's program |
| `shaders: splitting ...` and `shaders: building ...` | Translates the graphics effects. The longest part |
| `game:`, `pack:` and `time:` | **Done.** The first two say where the files are |

It says `[RED]`? See [When something goes wrong](#when-something-goes-wrong).

## 3. Copy the files to your device

**With the Windows installer:** copy the whole folder **`Sunflower Roms`** to your device. It has everything, except for keys and firmware if you
left them out. Never share it. Copy it rather than moving it: then everything is still on the PC if the cable comes loose.

**With the manual way:** in Windows Explorer, type `\\wsl.localhost\Ubuntu-24.04\home` into the address bar, open the folder with your user
name, and then `MLB The Show 26`. On the device, make a folder `Sunflower Roms`, and in it `MLB The Show 26`.

The game has to look like this in the end:

```text
Sunflower Roms/MLB The Show 26/MLB The Show 26 [0100AA7024094000][v1245184].nup
Sunflower Roms/MLB The Show 26/MLB The Show 26 [0100AA7024094000][v1245184].png
Sunflower Roms/MLB The Show 26/0100AA7024094000-work/android-pack/
```

With the manual way, check that you have:

- [ ] the `.nup`
- [ ] the `.png` with the same name, the game's picture
- [ ] the folder `0100AA7024094000-work` with the folder `android-pack` in it. You can leave out everything else in
      `0100AA7024094000-work`
- [ ] your `prod.keys`
- [ ] your firmware, as a folder or a `.zip`
- [ ] the driver's `.zip`, if you downloaded it yourself

**For both ways, with a cable:** connect the device, pull down its notifications, tap the one about USB and choose **File transfer**.
In Windows it shows up in Explorer. **With a memory card:** it has to be formatted as **exFAT**, because FAT32 can't hold
a file as big as the game. The game can stay on the card: the AYN Thor in the tests plays it from there.

**On a PC with Ubuntu itself** (not inside Windows), adding `--push` to the line in [part C](#c-make-the-game-files) copies all of it over USB. That
needs `adb` and **USB debugging** on the device. Ubuntu inside Windows doesn't see a USB device by itself.

## 4. Set up the app

With the installer's folder, everything you pick below is in **Sunflower Roms**: the app, **Keys and firmware**, and **GPU driver**.

1. **Install it.** Open the `.apk` in **Sunflower Roms**, or download the newest `sunflower-seeds-<version>.apk` from
   [Releases](https://github.com/henroids/sunflower-seeds-native/releases) and open it. Android asks whether this source
   may install apps: allow it, go back, and tap **Install**.
2. **Open Sunflower Seeds.** It leads you through four steps:

   | Step | What to do | It worked when it says |
   |---|---|---|
   | **Allow file access** | Turn on **All files access** for the app, and go back | **File access allowed** |
   | **Add your keys** | Pick your `prod.keys` | **prod.keys added** |
   | **Add your firmware** | Pick your firmware's folder or `.zip` | **Firmware added** |
   | **Where are your games?** | **Add a folder**, and pick `Sunflower Roms` | the number of games found |

3. **The driver.** Open **Settings** › **Graphics** › **GPU driver**. Under **From a file** tap **Pick a zip file** and
   choose the driver's `.zip`. Or pick a source under **Add a driver** and tap **Install** beside the driver. Then choose
   it under **On this phone**.
4. **The check.** **Settings** › **Help** › **Readiness check** says whether something is missing.
5. **Crowd control.** On Home, tap the cell **Crowd control** so that it says **ON**. It hides the crowd in the stands,
   and is the biggest gain in speed.
6. MLB The Show 26 is on Home. Tap **Play**.

You can delete the driver's `.zip`, the `.apk` and the copies of your keys and firmware from the device now. Keep the `.nup` and the
pack where they are: the game runs from them.

## 5. The first game

- **The first start takes longer.** The app prepares the graphics effects for your driver and shows how far it is. It
  does that again after you change the driver.
- **What is normal:** about 45 to 60 pictures a second on the field, depending on the device. The numbers are under
  [Tested devices](../../README.md#tested-devices).
- **The menu in the game:** a swipe in from the left edge opens the game menu, with **Stop the game**.
- **On-screen controls** are hidden until you touch the screen, and hide again when you use a controller.

## Updating

**The app:** tap **App** on Home. If there is a newer one, the page shows what is new and an **Update** button. Your game,
saves and settings stay.

**The game files:** seldom. If an update needs new ones, its notes say so. Then open the installer again, click **Make the
game files**, and copy **Sunflower Roms** again. It gets the newest tools by itself. By hand, in Ubuntu:

```sh
cd ~/sunflower-seeds-native && git pull
```

After that repeat [part C](#c-make-the-game-files), number 2, and copy the folder `android-pack` again.

**Back to an earlier version:** not tried. Android refuses to put an older version over a newer one, and removing the app
first can delete your saves.

## Settings to start with

| Setting | AYN Thor | Retroid Pocket Duo | Sony Xperia 1 V |
|---|---|---|---|
| Driver | Turnip Gen8 V39 | Turnip Gen8 V39 | Turnip Gen8 V39 |
| Crowd control | On | On | On |
| Mode | 1080p or 720p | **720p** | 720p, cooler |
| Use fast cores | As it comes | **On** | **On** |
| Everything else | As it comes | As it comes | As it comes |

[Why, and what was measured](../../README.md#recommended-setup).

## When something goes wrong

### On the PC

**The Windows installer** says why it stopped at the top of its window:

| It says | What to do |
|---|---|
| **Windows did not get the permission** | Click **Install Ubuntu** again and say **Yes** |
| **This Windows is too old for Ubuntu** | Run Windows Update, then open the file again |
| **Virtualization is off on this PC** | Turn it on in the PC's BIOS. The PC maker's help pages say where |
| **The download failed** | Check the internet connection and start again |
| **This update isn't supported** | The app needs the update it names |
| **This game isn't supported yet** | Another year, or another game. [What the app supports](../../README.md#supported-games) |
| **Not enough memory** | Close other programs and start again |

**With the manual way,** the reason is in the last line that starts with `[RED]`. The installer's log shows the same lines:

| It says | What to do |
|---|---|
| `... does not exist` | The path is wrong. Compare it with the table in [part B](#b-check-your-game-files), and keep the quotation marks |
| `no keys file at ...` | The path after `--keys` is wrong |
| `no base game among the inputs` | You gave only the update. Give the game's file too |
| `probe failed` or `nup failed` | The lines above say which file. Mostly keys that are too old for it, or a damaged file |
| `verify failed for ...` | The `.nup` came out damaged and was removed. Check the free space and start again |
| `... may be too small` | Not enough free space where the result goes |
| `the Linux builder needs Python 3.14` | The part `PEANUTS_PYTHON=...` is missing at the start of the line, or number 7 of [part A](#a-get-the-pc-ready) didn't finish |
| `the importer needs cmake and a C compiler` | Number 5 of [part A](#a-get-the-pc-ready) didn't finish |
| `Killed` | Not enough memory. Close other programs, and add `-- -J 2` at the end of the line |
| A version that isn't supported | Not update 1.0.19 |

### On the device

| What you see | What to do |
|---|---|
| Android doesn't install the `.apk` | The download is incomplete, or you have the app from someone else. Download it again. Don't remove an app that has your saves |
| **Not a prod.keys. Nothing was changed.** | You picked another file |
| **Add your keys first: the firmware is read with them** | Do the step before it |
| **Not read. Pick your own console's firmware, the same version as your keys** | The firmware and the keys are from different versions |
| The game isn't on Home | **Settings** › **Library** › **Rescan**. Then compare the folders with [step 3](#3-copy-the-files-to-your-device) |
| The game asks to be prepared | The folder `android-pack` is missing or not beside the `.nup`. The app can't make it on the device |
| Black screen, or it closes at the start | The driver. Choose Turnip Gen8 V39 for this game |
| Flicker or blocks of noise in pictures of players | On the Duo: any driver but Turnip Gen8 V39 |
| It gets slow after some minutes | The device is too warm. Set **Mode** to 720p, and give it air |
| Slow from the start | **Crowd control** is off |

Still stuck? **Settings** › **Help** › **Share log** makes a file that says what happened. Then
[report it](../../README.md#report-a-problem). Never attach the game, the
`.nup`, the pack, keys or firmware to anything.

## Removing it

Uninstalling the app can delete your saves. First set **Settings** › **Library** › **Saves folder** to a folder of your
own: the app copies the saves there, and they stay. The folder `Sunflower Roms` stays; delete it by hand. On the PC, delete the folders
`mlb-the-show-tools` and `MLB The Show` (by hand: `sunflower-seeds-native` and `MLB The Show 26`) and `peanuts-env` in Ubuntu, or all of Ubuntu with `wsl --unregister Ubuntu-24.04`. **That removes
everything in it.**
