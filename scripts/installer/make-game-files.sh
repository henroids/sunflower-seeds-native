# The part of MLB The Show Setup that runs in Ubuntu inside Windows (WSL). window.ps1 starts it in its own folder, where files.txt says which
# files were picked: no path goes through a command line, where brackets and spaces in a name would be read as something else.
#   bash make-game-files.sh          make the game files (tools: install the basic tools, as root; stop: end a run that is going on)
# Lines that start with ## are for the window. Which game and year it is comes from the files; what is supported, from the repository's profiles.
set -u
stop() { echo "##STOP $*"; exit 1; }
if [ "${1:-}" = tools ]; then
    tools="git cmake gcc g++ zlib1g-dev curl"
    dpkg -s $tools >/dev/null 2>&1 && exit
    echo "installing $tools"
    apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $tools ||
        stop "The basic tools could not be installed. Check the internet connection."
    exit
fi
repo=~/mlb-the-show-tools env=~/peanuts-env out=~/"MLB The Show"
mkdir -p "$out"
running=$out/running
if [ "${1:-}" = stop ]; then
    [ ! -s "$running" ] || kill -TERM -- "-$(cat "$running")" 2>/dev/null
    exit 0
fi
# A process group of its own, so that stop reaches every tool this starts
[ "${1:-}" = go ] || exec setsid -w bash "$0" go
echo $$ > "$running"
trap 'rm -f "$running"' EXIT
here=$PWD
picked() {
    path=$(tr -d '\r' < files.txt | sed -n "s/^$1=//p")
    case $path in
        '') ;;
        '\\wsl.localhost\'*|'\\wsl$\'*) echo "/${path#'\\'*'\'*'\'}" | tr '\\' / ;;   # a file in Ubuntu itself: a .nup made before
        *) wslpath -a "$path" || stop "Ubuntu can't open $path. Put it on a drive of this PC." ;;
    esac
}
game=$(picked Game) || { echo "$game"; exit 1; }
update=$(picked Update) || { echo "$update"; exit 1; }
keys=$(picked Keys) || { echo "$keys"; exit 1; }
firmware=$(picked Firmware) || { echo "$firmware"; exit 1; }
offline="The download failed. Check the internet connection."

echo "getting the latest tools"
if [ -d "$repo/.git" ]; then
    git -C "$repo" pull -q --ff-only || stop "$offline"
else
    git clone -q --depth 1 https://github.com/henroids/sunflower-seeds-native "$repo" || stop "$offline"
fi
cd "$repo" || stop "The tools are missing."
if ! "$env/bin/python" scripts/packer_env.py --quiet >/dev/null 2>&1; then
    echo "getting the packer's tools"
    curl -fsSL -o ~/micromamba https://github.com/mamba-org/micromamba-releases/releases/latest/download/micromamba-linux-64 || stop "$offline"
    chmod +x ~/micromamba
    ~/micromamba create -y -q -p "$env" -f packer/environment.yml || stop "The packer's tools could not be installed."
fi

echo "##STEP 1"
log=$out/log.txt
set -- "$game"
[ -z "$update" ] || set -- "$@" "$update"
# (the importer ends its counting lines with a carriage return)
case $game in *.nup) ;; *) set -- "$@" --keys "$keys" --nup "$out" ;; esac
PEANUTS_PYTHON=$env/bin/python sh scripts/peanuts-build.sh "$@" 2>&1 | stdbuf -oL tr '\r' '\n' | tee "$log"
if [ "${PIPESTATUS[0]}" -ne 0 ]; then
    grep -q "^Killed\|exit code -9\|signal 9" "$log" && stop "Not enough memory. Close other programs and try again."
    grep -q "\[RED\] no profile for" "$log" && stop "This game isn't supported yet."
    need=$(sed -n 's/.*has no build for update.*supports: v[0-9]* (\([^)]*\)).*/\1/p' "$log" | tail -n 1)
    [ -z "$need" ] || stop "This update isn't supported. The app needs update $need."
    why=$(grep "\[RED\]" "$log" | tail -n 1)
    stop "${why:-The reason is in the lines below.}"
fi

echo "##STEP 4"
nup=$(sed -n 's/^game:   //p' "$log" | tail -n 1)
pack=$(sed -n 's/^pack:   //p' "$log" | tail -n 1)
[ -f "$nup" ] && [ -d "$pack" ] || stop "The game files are missing."
# The game's own folder, by its name without the marks and tags. Hard links, so the folder to copy takes no room of its own (a copy where
# there can be none: a .nup kept on a Windows drive)
put() { cp -rl "$1" "$2" 2>/dev/null || cp -r "$1" "$2"; }
name=$(basename "$nup" .nup | LC_ALL=C sed 's/ *\[[^]]*\]//g; s/\xc2\xae//g; s/\xe2\x84\xa2//g; s/  */ /g; s/^ //; s/ $//')
send=$out/"Copy to your device"
all=$send/"Sunflower Roms"
to=$all/${name:?}
work=$to/$(basename "$(dirname "$pack")")
rm -rf "${to:?}"
mkdir -p "$work" && put "$nup" "$to/" && put "$pack" "$work/" || stop "The files could not be put together."
icon=${nup%.nup}.png
[ ! -f "$icon" ] || put "$icon" "$to/"

# Everything else the device needs goes into the same folder: the app, the driver, the keys and the firmware. What can't be had doesn't stop
# the run: the window names it (##LACKS), and the app asks for it on the device
got=$out/downloads
mkdir -p "$got"
load() {   # address, file, SHA-256 ('' when none is known): a file that is here and right is not loaded again
    right() { [ -s "$1" ] && { [ -z "$2" ] || echo "$2  $1" | sha256sum -c --status; }; }
    right "$got/$2" "$3" && return
    curl -fsSL --retry 2 -o "$got/$2.part" "$1" && right "$got/$2.part" "$3" && mv "$got/$2.part" "$got/$2"
}
rm -f "${all:?}"/sunflower-seeds-*.apk
rm -rf "${all:?}/GPU driver" "${all:?}/Keys and firmware"
echo "getting the app"
# (by its tags: GitHub's list of releases answers only so many askers an hour, and its "latest" can be the test app)
app=
for v in $(git ls-remote --tags --refs https://github.com/henroids/sunflower-seeds-native 'sunflower-v*' | sed 's/.*sunflower-v//' | sort -rV | head -n 3); do
    file=sunflower-seeds-$v.apk
    load "https://github.com/henroids/sunflower-seeds-native/releases/download/sunflower-v$v/$file" "$file" "" && put "$got/$file" "$all/" && app=$v && break
done
[ -n "$app" ] || echo "##LACKS the app"
echo "getting the GPU driver"
mkdir -p "$all/GPU driver"
while IFS="$(printf '\t')" read -r file sum url devices; do
    case $file in ''|'#'*) continue ;; esac
    load "$url" "$file" "$sum" && put "$got/$file" "$all/GPU driver/" || echo "##LACKS the GPU driver"
done < scripts/installer/drivers.tsv
# The keys and the firmware, each as the person chose it (KeysHow, FirmwareHow: window.ps1): Copy, Move or Leave. Move keeps the file in "Your files"
# here, compares it with the person's own, and only then says ##MOVED: the window takes the original away when the whole run has ended well
mine=$out/"Your files"
mkdir -p "$all/Keys and firmware"
take() {   # from, to: a file, or a folder's .nca files and nothing else that lies in it
    if [ -d "$1" ]; then (shopt -s nullglob nocaseglob; mkdir -p "$2" && cp -r "$1"/*.nca "$2/"); else cp "$1" "$2"; fi
}
same() {
    [ -d "$1" ] || { cmp -s "$1" "$2"; return; }
    (shopt -s nullglob nocaseglob; for f in "$1"/*.nca; do diff -rq "$f" "$2/${f##*/}" >/dev/null || exit 1; done)
}
include() {   # Keys or Firmware, the file, its name in the folder, what the window calls it
    how=$(tr -d '\r' < "$here/files.txt" | sed -n "s/^$1How=//p") from=$2 moved=
    if [ -z "$from" ] || [ "$how" = Leave ]; then echo "##LACKS $4"; return; fi
    case $from in "$mine"/*) how=Copy ;; esac   # moved in an earlier run: this is the one that is kept
    if [ "$how" = Move ]; then
        new=${mine:?}/new
        rm -rf "$new" && mkdir -p "$new" && take "$from" "$new/$3" && same "$from" "$new/$3" && rm -rf "${mine:?}/${3:?}" && mv "$new/$3" "$mine/$3" &&
            moved=$mine/$3 from=$mine/$3 || echo "$4 could not be moved, so the original stays where it is"
    fi
    take "$from" "$all/Keys and firmware/$3" || { echo "##LACKS $4"; return; }
    [ -z "$moved" ] || echo "##MOVED $1 $(wslpath -w "$moved")"
}
include Keys "$keys" prod.keys "your prod.keys"
case $firmware in *.[Zz][Ii][Pp]) name=firmware.zip ;; *) name=firmware ;; esac
include Firmware "$firmware" "$name" "your firmware"
rmdir "$all/Keys and firmware" 2>/dev/null
cat > "$all/Read me first.txt" <<'END'
MLB The Show on your device

Copy this whole folder, Sunflower Roms, to your device. Then, on the device:

1. Open the sunflower-seeds .apk in this folder to install the app.
2. Open Sunflower Seeds and allow file access.
3. Add your keys: "Keys and firmware", prod.keys. Not there? Then you left them
   out: pick your own.
4. Add your firmware: "Keys and firmware", firmware (a folder or a .zip).
5. Add this folder, Sunflower Roms, as your games folder.
6. Settings > Graphics > GPU driver > Pick a zip file: "GPU driver", the .zip there.
   Then choose it under "On this phone".
7. Play.

After that you can delete "Keys and firmware", "GPU driver" and the .apk from the
device. Keep the game's own folder: the game runs from it.

Never share this folder. It holds your own game, keys and firmware.
END
sed -i 's/$/\r/' "$all/Read me first.txt"
# The person's own files go only after the finished .nup was read whole and every part of it matched (Bin: window.ps1)
if grep -q "^Bin=1" "$here/files.txt" && [ "$game" != "$nup" ]; then
    echo "checking the finished .nup once more"
    if .build/nximport/nximport_cli verify "$nup" | tee -a "$log" | grep -q ": ok, "; then
        echo "##CHECKED $(wslpath -w "$nup")"
    else
        echo "the check did not pass: your own files stay where they are"
    fi
fi
echo "##DONE $(wslpath -w "$send")"
