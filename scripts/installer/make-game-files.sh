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
to=$send/"Sunflower Roms/$name"
work=$to/$(basename "$(dirname "$pack")")
rm -rf "$to"
mkdir -p "$work" && put "$nup" "$to/" && put "$pack" "$work/" || stop "The files could not be put together."
icon=${nup%.nup}.png
[ ! -f "$icon" ] || put "$icon" "$to/"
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
