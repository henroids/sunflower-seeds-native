#!/bin/bash
# Runs the Ubuntu half of MLB The Show Setup (scripts/installer/make-game-files.sh) from start to end, with a stand-in for the builder and its game but
# the real downloads, and checks that the finished folder holds everything a device needs. In .github/workflows/installer.yml.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); export HOME=$t/home; mkdir -p "$HOME/peanuts-env/bin" "$t/bin" "$t/run" "$t/pc/My [Games] & more/fw/a.nca"
in="$t/pc/My [Games] & more"
printf '#!/bin/sh\ncase $1 in *packer_env.py) exit 0 ;; esac\nexec python3 "$@"\n' > "$HOME/peanuts-env/bin/python"
printf '#!/bin/sh\n[ "$1" = -a ] || printf "win:"\nprintf "%%s\\n" "$2"\n' > "$t/bin/wslpath"
chmod +x "$HOME/peanuts-env/bin/python" "$t/bin/wslpath"; export PATH=$t/bin:$PATH
mkdir -p "$HOME/mlb-the-show-tools/scripts" "$HOME/mlb-the-show-tools/.git"
printf '#!/bin/sh\n[ "$1" != ls-remote ] || exec %s "$@"\nexit 0\n' "$(command -v git)" > "$t/bin/git"; chmod +x "$t/bin/git"   # (its pull: the tree here is the one to test)
cp -r "$root/scripts/installer" "$HOME/mlb-the-show-tools/scripts/"
cat > "$HOME/mlb-the-show-tools/scripts/peanuts-build.sh" <<'B'
while [ $# -gt 0 ]; do [ "$1" = --nup ] && out=$2; shift; done
n="$out/MLB® The Show™ 26 [0100AA7024094000][v1245184]"; mkdir -p "$out/0100AA7024094000-work/android-pack"
echo game > "$n.nup"; echo icon > "$n.png"; echo pack > "$out/0100AA7024094000-work/android-pack/pack.tsv"
echo "game:   $n.nup"; echo "pack:   $out/0100AA7024094000-work/android-pack"
B
echo g > "$in/g.nsp"; echo k > "$in/my prod.keys"; echo n > "$in/fw/a.nca/00"; echo n > "$in/fw/b.nca"
cp "$root/scripts/installer/make-game-files.sh" "$t/run/"; cd "$t/run"
printf 'Game=%s\r\nUpdate=\r\nKeys=%s\r\nFirmware=%s\r\nBin=0\r\n' "$in/g.nsp" "$in/my prod.keys" "$in/fw" > files.txt
bash make-game-files.sh | tee said.txt
all="$HOME/MLB The Show/Copy to your device/Sunflower Roms"
(cd "$all" && find . -type f -printf '%P  %s\n' | sort)
if grep "##LACKS" said.txt; then exit 1; fi
cd "$all"
for f in sunflower-seeds-1.*.apk "GPU driver/Turnip_Gen8_V39.zip" "Keys and firmware/prod.keys" "Keys and firmware/firmware/a.nca/00" "Keys and firmware/firmware/b.nca" \
    "MLB The Show 26/MLB® The Show™ 26 [0100AA7024094000][v1245184].nup" "MLB The Show 26/0100AA7024094000-work/android-pack/pack.tsv" "Read me first.txt"; do [ -s "$f" ] || { echo "not there: $f"; exit 1; }; done
[ "$(ls "$HOME/MLB The Show/Copy to your device")" = "Sunflower Roms" ] || { echo "more than one folder"; exit 1; }
unzip -l "GPU driver/Turnip_Gen8_V39.zip" | grep meta.json; unzip -l sunflower-seeds-1.*.apk | grep classes.dex
# again, with a zip, and without keys and firmware: what was there before does not stay
cd "$t/run"; cp "$all/GPU driver/Turnip_Gen8_V39.zip" "$in/F.ZIP"
printf 'Game=%s\r\nUpdate=\r\nKeys=%s\r\nFirmware=%s\r\nBin=0\r\n' "$in/g.nsp" "$in/my prod.keys" "$in/F.ZIP" > files.txt
bash make-game-files.sh > said.txt; [ "$(LC_ALL=C ls "$all/Keys and firmware")" = "$(printf 'firmware.zip\nprod.keys')" ] || { cat said.txt; ls "$all/Keys and firmware"; exit 1; }
printf 'Game=%s\r\nUpdate=\r\nKeys=\r\nFirmware=\r\nBin=0\r\n' "$in/g.nsp" > files.txt
bash make-game-files.sh > said.txt; { [ "$(grep -c '##LACKS your' said.txt)" = 2 ] && grep -q "##DONE win:" said.txt; } || { cat said.txt; exit 1; }
# moved: the kept files are the same as the person's, nothing but .nca files is taken, and the next run, from the kept files, still has them
echo picture > "$in/fw/holiday.jpg"
printf 'Game=%s\r\nUpdate=\r\nKeys=%s\r\nFirmware=%s\r\nKeysHow=Move\r\nFirmwareHow=Move\r\nBin=0\r\n' "$in/g.nsp" "$in/my prod.keys" "$in/fw" > files.txt
mine="$HOME/MLB The Show/Your files"
bash make-game-files.sh > said.txt; grep "##MOVED" said.txt
[ "$(grep -c "##MOVED" said.txt)" = 2 ] && cmp "$in/my prod.keys" "$mine/prod.keys" && [ "$(LC_ALL=C ls "$mine/firmware" "$all/Keys and firmware/firmware" | grep -c 'nca$')" = 4 ] && [ ! -e "$mine/firmware/holiday.jpg" ] && [ -s "$in/fw/b.nca" ]
sed -i "s|^Keys=.*|Keys=$mine/prod.keys\r|; s|^Firmware=.*|Firmware=$mine/firmware\r|" files.txt
bash make-game-files.sh > said.txt; if grep "##MOVED\|##LACKS" said.txt; then exit 1; fi
[ -s "$mine/prod.keys" ] && [ -s "$mine/firmware/b.nca" ] && [ -s "$all/Keys and firmware/prod.keys" ] && [ -s "$all/Keys and firmware/firmware/a.nca/00" ]
# left out, though they are picked
sed -i 's/How=Move/How=Leave/' files.txt; bash make-game-files.sh > said.txt; [ "$(grep -c '##LACKS your' said.txt)" = 2 ] && [ ! -e "$all/Keys and firmware" ] && [ -s "$mine/prod.keys" ]
echo "ok: one folder with everything"
