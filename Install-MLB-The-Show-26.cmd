@echo off
rem MLB The Show 26 for Sunflower Seeds: double-click this file on Windows 10 or 11.
rem It makes the game files for your device from your own game, update and keys. See
rem https://github.com/henroids/sunflower-seeds-native/blob/main/peanuts-docs/players/install-mlb-the-show-26.md
set "SEEDS_SELF=%~f0"
powershell -NoProfile -STA -ExecutionPolicy Bypass -Command "$t = [IO.File]::ReadAllText($env:SEEDS_SELF); & ([ScriptBlock]::Create($t.Substring($t.IndexOf('#' + 'WINDOW'))))"
if errorlevel 1 pause
exit /b
#WINDOW
# The window. It runs in the PowerShell that comes with Windows (5.1). The work itself is the
# script in $Linux below: it runs in Ubuntu inside Windows (WSL), started as a background job.
# Nothing of the game is downloaded or uploaded, and the files you pick are only read.
$ErrorActionPreference = 'Stop'
$Distro = 'Ubuntu-24.04'
$State = Join-Path $env:LOCALAPPDATA 'Sunflower Seeds'
$Memo = Join-Path $State 'files.txt'

# It runs in the folder $State, where files.txt says which files were picked: no path goes through
# a command line, where brackets and spaces in a name would be read as something else.
# Lines that start with ## are for the window.
$Linux = @'
set -u
stop() { echo "##STOP $*"; exit 1; }
if [ "${1:-}" = tools ]; then   # as root
    tools="git cmake gcc g++ zlib1g-dev curl"
    dpkg -s $tools >/dev/null 2>&1 && exit
    echo "##STEP Installing the basic tools"
    apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $tools ||
        stop "The basic tools could not be installed. Check the internet connection."
    exit
fi
repo=~/mlb-the-show-26-tools env=~/peanuts-env out=~/"MLB The Show 26"
picked() {
    path=$(tr -d '\r' < files.txt | sed -n "s/^$1=//p")
    [ -z "$path" ] || wslpath -a "$path" || stop "Ubuntu can't open $path. Put it on a drive of this PC."
}
game=$(picked Game) || { echo "$game"; exit 1; }
update=$(picked Update) || { echo "$update"; exit 1; }
keys=$(picked Prod) || { echo "$keys"; exit 1; }
step() { echo "##STEP $*"; }

step Getting the latest tools
if [ -d "$repo/.git" ]; then
    git -C "$repo" pull -q --ff-only || stop "The tools could not be updated. Check the internet connection."
else
    git clone -q --depth 1 https://github.com/henroids/sunflower-seeds-native "$repo" || stop "The download failed. Check the internet connection."
fi
cd "$repo" || stop "The tools are missing."
if ! "$env/bin/python" scripts/packer_env.py --quiet >/dev/null 2>&1; then
    curl -fsSL -o ~/micromamba https://github.com/mamba-org/micromamba-releases/releases/latest/download/micromamba-linux-64 ||
        stop "The download failed. Check the internet connection."
    chmod +x ~/micromamba
    ~/micromamba create -y -q -p "$env" -f packer/environment.yml || stop "The packer's tools could not be installed."
fi

step Making the game files. The first time takes long
mkdir -p "$out"
log=$out/log.txt
set -- "$game"
[ -z "$update" ] || set -- "$@" "$update"
PEANUTS_PYTHON=$env/bin/python sh scripts/peanuts-build.sh "$@" --keys "$keys" --nup "$out" 2>&1 | tee "$log"
if [ "${PIPESTATUS[0]}" -ne 0 ]; then
    grep -q "^Killed\|exit code -9\|signal 9" "$log" && stop "Not enough memory. Close other programs and try again."
    why=$(grep "\[RED\]" "$log" | tail -n 1)
    stop "${why:-The reason is in the last lines above.}"
fi

step Putting the files together
nup=$(sed -n 's/^game:   //p' "$log" | tail -n 1)
pack=$(sed -n 's/^pack:   //p' "$log" | tail -n 1)
[ -f "$nup" ] && [ -d "$pack" ] || stop "The game files are missing."
# Hard links: the folder to copy takes no room of its own
send=$out/"Copy to your device"
rm -rf "$send"
to=$send/"Sunflower Roms/MLB The Show 26"
work=$to/$(basename "$(dirname "$pack")")
mkdir -p "$work" && cp -l "$nup" "$to/" && cp -rl "$pack" "$work/" || stop "The files could not be put together."
icon=${nup%.nup}.png
[ ! -f "$icon" ] || cp -l "$icon" "$to/"
echo "##DONE $(wslpath -w "$send")"
'@

# Runs in the background and hands its lines to the window
$Job = {
  param($Distro, $State)
  [Console]::OutputEncoding = [Text.Encoding]::UTF8
  Set-Location -LiteralPath $State   # (Ubuntu starts in the same folder)
  & wsl.exe -d $Distro -u root -- bash make-game-files.sh tools 2>&1 | ForEach-Object { "$_" }
  if ($LASTEXITCODE) { return }
  & wsl.exe -d $Distro -- bash make-game-files.sh 2>&1 | ForEach-Object { "$_" }
}

function HaveUbuntu {
  if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return $false }
  # (wsl.exe answers in UTF-16: the zero bytes go)
  $names = @(& wsl.exe -l -q) -replace "`0", '' | ForEach-Object { $_.Trim() }
  return $names -contains $Distro
}

$files = [ordered]@{ Game = ''; Update = ''; Prod = '' }
$kinds = @{ Game = 'Your game (*.nsp, *.xci, *.nsz, *.xcz)|*.nsp;*.xci;*.nsz;*.xcz'; Prod = 'prod.keys|*.keys|All files|*.*' }
$kinds.Update = $kinds.Game
if (Test-Path -LiteralPath $Memo) {
  foreach ($line in (Get-Content -LiteralPath $Memo -Encoding UTF8)) {
    $name, $path = $line -split '=', 2
    if ($path -and $files.Contains($name) -and (Test-Path -LiteralPath $path)) { $files[$name] = $path }
  }
}
$script:job = $null; $script:ready = ''; $script:stopped = $false

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$form = New-Object Windows.Forms.Form -Property @{
  Text = 'MLB The Show 26 for Sunflower Seeds'; ClientSize = '760, 560'; StartPosition = 'CenterScreen'
  FormBorderStyle = 'FixedSingle'; MaximizeBox = $false; BackColor = '#10241B'; ForeColor = '#F4EFDC'
  Font = New-Object Drawing.Font('Segoe UI', 10)
}
function AddLabel([string]$text, [int]$x, [int]$y, [int]$w, [int]$h) {
  $l = New-Object Windows.Forms.Label -Property @{ Text = $text; Left = $x; Top = $y; Width = $w; Height = $h; AutoEllipsis = $true }
  $form.Controls.Add($l); return $l
}
function AddButton([string]$text, [int]$x, [int]$y, [int]$w, [scriptblock]$click) {
  $b = New-Object Windows.Forms.Button -Property @{ Text = $text; Left = $x; Top = $y; Width = $w; Height = 32; BackColor = '#F4EFDC'; ForeColor = '#10241B'; FlatStyle = 'Flat' }
  $b.Add_Click($click); $form.Controls.Add($b); return $b
}
[void](AddLabel 'Your own game, update and keys. They are only read, and nothing is uploaded.' 20 16 720 24)

$shown = @{}; $row = 52
$names = [ordered]@{ Game = 'Game'; Update = 'Update 1.0.19'; Prod = 'prod.keys' }
$pick = {   # (the button's Tag says which file)
  $kind = [string]$this.Tag
  $ask = New-Object Windows.Forms.OpenFileDialog -Property @{ Title = "Choose: $($names[$kind])"; Filter = $kinds[$kind] }
  if ($ask.ShowDialog($form) -ne [Windows.Forms.DialogResult]::OK) { return }
  $files[$kind] = $ask.FileName
  New-Item -ItemType Directory -Force -Path $State | Out-Null
  # (without the mark that Set-Content puts at the start of a UTF-8 file)
  [IO.File]::WriteAllLines($Memo, [string[]]@($files.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }))
  Refresh
}
$choose = foreach ($kind in $names.Keys) {
  [void](AddLabel $names[$kind] 20 ($row + 6) 120 24)
  $shown[$kind] = AddLabel '' 145 ($row + 6) 470 24
  $b = AddButton 'Choose' 630 $row 110 $pick
  $b.Tag = $kind; $b
  $row += 42
}
$status = AddLabel '' 20 232 720 44
$log = New-Object Windows.Forms.TextBox -Property @{
  Left = 20; Top = 280; Width = 720; Height = 260; Multiline = $true; ReadOnly = $true; WordWrap = $false; ScrollBars = 'Vertical'
  BackColor = '#0A1711'; ForeColor = '#B9C7B4'; BorderStyle = 'None'; Font = New-Object Drawing.Font('Consolas', 9)
}
$form.Controls.Add($log)

$main = AddButton '' 20 186 350 {
  if (-not (HaveUbuntu)) {
    try {
      Start-Process wsl.exe -ArgumentList "--install -d $Distro" -Verb RunAs -Wait
      $status.Text = 'Restart Windows. If a black window asks for a user name and a password, choose them. Then open this file again.'
    } catch { $status.Text = 'Windows did not get the permission, so nothing was installed.' }
    return
  }
  [IO.File]::WriteAllText((Join-Path $State 'make-game-files.sh'), $Linux.Replace("`r", ''))
  $log.Clear(); $script:ready = ''; $script:stopped = $false
  $script:job = Start-Job -ScriptBlock $Job -ArgumentList $Distro, $State
  $timer.Start(); Refresh
}
$open = AddButton 'Open the finished files' 390 186 350 { Start-Process explorer.exe -ArgumentList "`"$($script:ready)`"" }

function Refresh {
  $ubuntu = HaveUbuntu; $busy = $null -ne $script:job
  foreach ($kind in $names.Keys) {
    $none = $(if ($kind -eq 'Update') { 'Leave empty if the game''s file holds it' } else { 'Not chosen yet' })
    $shown[$kind].Text = $(if ($files[$kind]) { $files[$kind] } else { $none })
  }
  foreach ($b in $choose) { $b.Enabled = -not $busy }
  $main.Text = $(if ($busy) { 'Working. Keep this window open' } elseif ($ubuntu) { 'Make the game files' } else { 'Install Ubuntu, once' })
  $main.Enabled = -not $busy -and (-not $ubuntu -or ($files.Game -and $files.Prod))
  $open.Enabled = [bool]$script:ready
}
function TakeLine([string]$line) {
  switch -Regex ($line) {
    '^##STEP (.*)' { $status.Text = $Matches[1] + '.'; $log.AppendText("== $($Matches[1])`r`n"); return }
    '^##STOP (.*)' { $script:stopped = $true; $status.Text = 'Stopped: ' + $Matches[1]; return }
    '^##DONE (.*)' {
      $script:ready = $Matches[1]
      $status.Text = 'Done. Copy the folder "Sunflower Roms" to your device, with your prod.keys and firmware. Never share these files.'
      return
    }
    default { $log.AppendText("$line`r`n") }
  }
}
$timer = New-Object Windows.Forms.Timer -Property @{ Interval = 400 }
$timer.Add_Tick({
  $over = $script:job.State -ne 'Running'
  foreach ($line in @(Receive-Job $script:job -ErrorAction SilentlyContinue)) { TakeLine "$line" }
  if (-not $over) { return }
  $timer.Stop(); Remove-Job $script:job -Force; $script:job = $null
  if (-not $script:ready -and -not $script:stopped) { $status.Text = 'Stopped. The reason is in the last lines below. Starting again uses what is finished.' }
  Refresh
})
$form.Add_FormClosing({
  if ($null -eq $script:job) { return }
  $answer = [Windows.Forms.MessageBox]::Show('Still working. Stop and close? Starting again later uses what is finished.', $form.Text, 'YesNo')
  if ($answer -eq 'No') { $_.Cancel = $true; return }
  $timer.Stop(); Stop-Job $script:job; Remove-Job $script:job -Force
})
Refresh
[void]$form.ShowDialog()
