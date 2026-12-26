# The window of MLB The Show Setup, in the Sunflower Seeds app's look (Scoreboard.java, BulbBoard.java). It runs in the PowerShell that comes with
# Windows (5.1). scripts/build_installer.py puts it, window.xaml, make-game-files.sh and the art into one file, MLB-The-Show-Setup.cmd: change them
# here, then build. The work itself is make-game-files.sh: it runs in Ubuntu inside Windows (WSL), started as a background job. Nothing of the game
# is downloaded or uploaded, and the files you pick are only read, unless you ask for them to go to the Recycle Bin (Bin-Files).
$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = '1'   # wsl.exe's own messages as readable text in the log
$Layout = @'
@@window.xaml@@
'@
$Question = @'
@@question.xaml@@
'@
$Linux = @'
@@make-game-files.sh@@
'@
$Art = @'
@@art@@
'@
# The app's background seeds: # a lit bulb
$Seeds = @'
@@seeds@@
'@
$Distro = 'Ubuntu-24.04'
$State = Join-Path $env:LOCALAPPDATA 'MLB The Show Setup'
$Memo = Join-Path $State 'files.txt'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# Runs in the background and hands its lines to the window
$Behind = {
  param($Distro, $State)
  [Console]::OutputEncoding = [Text.Encoding]::UTF8
  Set-Location -LiteralPath $State   # (Ubuntu starts in the same folder)
  & wsl.exe -d $Distro -u root -- bash make-game-files.sh tools 2>&1 | ForEach-Object { "$_" }
  if ($LASTEXITCODE) { return }
  & wsl.exe -d $Distro -- bash make-game-files.sh 2>&1 | ForEach-Object { "$_" }
}

function HaveUbuntu {
  if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return $false }
  # (an older wsl.exe answers in UTF-16 all the same: the zero bytes go)
  $names = @(& wsl.exe -l -q) -replace "`0", '' | ForEach-Object { $_.Trim() }
  return $names -contains $Distro
}

# ---------- The window ----------
New-Item -ItemType Directory -Force -Path $State | Out-Null
$look = Join-Path $State 'look'
New-Item -ItemType Directory -Force -Path $look | Out-Null
foreach ($line in $Art -split "`r?`n") {
  $name, $data = $line -split ' ', 2
  $file = Join-Path $look $name
  if (-not (Test-Path -LiteralPath $file)) { [IO.File]::WriteAllBytes($file, [Convert]::FromBase64String($data)) }
}
$window = [Windows.Markup.XamlReader]::Parse($Layout)
$ui = @{}
foreach ($name in 'Header', 'CloseButton', 'SmallButton', 'Board', 'Logo', 'DimLogo', 'Now', 'Note', 'Cells', 'Innings', 'MainButton', 'OpenButton', 'BinBox', 'Log') { $ui[$name] = $window.FindName($name) }
foreach ($font in @{ Pixel = 'Silkscreen'; Led = 'VT323'; Sans = 'Space Grotesk' }.GetEnumerator()) {
  $family = New-Object Windows.Media.FontFamily -ArgumentList ([Uri]"$look\"), "./#$($font.Value), Segoe UI"
  $window.Resources[$font.Key] = $family.PSObject.BaseObject   # (WPF does not take PowerShell's wrapper of it)
}
function Picture([string]$name) {   # (read whole, so the file is not held open)
  $b = New-Object Windows.Media.Imaging.BitmapImage
  $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri](Join-Path $look $name); $b.EndInit()
  return $b
}
$ui.Logo.Source = Picture 'seed.png'
$window.Icon = $ui.DimLogo.Source = $ui.Logo.Source

# The bulb board: unlit bulbs over the whole page, and seeds that move across it one bulb at a time
$pitch = 7.0
function Bulb([double]$x, [double]$y) { New-Object Windows.Media.EllipseGeometry -ArgumentList (New-Object Windows.Point -ArgumentList (($x + 0.5) * $pitch), (($y + 0.5) * $pitch)), ($pitch * 0.36), ($pitch * 0.36) }
function Paint([string]$color) { return [Windows.Media.BrushConverter]::new().ConvertFromString($color) }
$tile = New-Object Windows.Media.DrawingBrush -ArgumentList (New-Object Windows.Media.GeometryDrawing -ArgumentList (Paint '#141912'), $null, (Bulb 0 0))
$tile.TileMode = 'Tile'; $tile.ViewportUnits = 'Absolute'; $tile.ViewboxUnits = 'Absolute'
$tile.Viewport = $tile.Viewbox = New-Object Windows.Rect -ArgumentList 0, 0, $pitch, $pitch
[void]$ui.Board.Children.Add((New-Object Windows.Shapes.Rectangle -Property @{ Width = 820; Height = 630; Fill = $tile }))
$columns = [int](820 / $pitch) + 1
$drift = foreach ($spot in @(0, 86, 2, 3), @(1, 30, 60, 4), @(2, 58, 24, 3), @(1, 8, 32, 5), @(0, 104, 54, 4)) {   # pattern, column, row, ticks a step
  $group = New-Object Windows.Media.GeometryGroup
  $rows = @(($Seeds -split "`r?`n`r?`n")[$spot[0]] -split "`r?`n")
  for ($y = 0; $y -lt $rows.Count; $y++) { for ($x = 0; $x -lt $rows[$y].Length; $x++) { if ($rows[$y][$x] -eq '#') { $group.Children.Add((Bulb $x $y)) } } }
  $group.Freeze()
  $path = New-Object Windows.Shapes.Path -Property @{ Data = $group; Fill = (Paint '#E9A93F'); Opacity = 0.17 }
  [Windows.Controls.Canvas]::SetTop($path, $spot[2] * $pitch)
  [void]$ui.Board.Children.Add($path)
  @{ Path = $path; Column = $spot[1]; Every = $spot[3] }
}
$script:beat = 0
function Drift {
  foreach ($s in $drift) {
    if ($script:beat % $s.Every) { continue }
    [Windows.Controls.Canvas]::SetLeft($s.Path, $s.Column * $pitch)
    $s.Column = $(if ($s.Column -ge $columns) { -16 } else { $s.Column + 1 })
  }
}
Drift

# The seed is lit while nothing runs. While it works it lights up from the bottom with the whole job, over a dim one, as on the app's loading screen
# (PrepareCover.java). It never goes back, though each step counts from 0 again
$Parts = 0, 0.05, 0.25, 0.45, 0.95, 1   # where each step begins (about: the graphics take the longest)
$script:fill = 1.0; $script:lit = 1.0   # how far it is to be lit, and how far it is
function Fill([double]$to) { if ($to -gt $script:fill) { $script:fill = $to } }
function Glow {   # a little nearer with each tick
  $gap = $script:fill - $script:lit
  if ($gap -eq 0) { return }
  $script:lit = $(if ([Math]::Abs($gap) -lt 0.004) { $script:fill } else { $script:lit + $gap * 0.15 })
  $top = 99.5 - 80.5 * $script:lit   # the seed's own lowest and highest bulb in the picture
  $ui.Logo.Clip = New-Object Windows.Media.RectangleGeometry -ArgumentList (New-Object Windows.Rect -ArgumentList 0, $top, 118, (118 - $top))
}

function AddText($panel, [string]$style, [string]$text) {
  $t = New-Object Windows.Controls.TextBlock -Property @{ Text = $text; Style = $window.Resources[$style] }
  [void]$panel.Children.Add($t); return $t
}
# The status cells: Ubuntu, and the files, each a button
$cells = @{}
foreach ($kind in 'Ubuntu', 'Game', 'Update', 'Keys', 'Firmware') {
  $stack = New-Object Windows.Controls.StackPanel
  [void](AddText $stack 'LabelText' $(if ($kind -eq 'Keys') { 'PROD.KEYS' } else { $kind.ToUpper() }))
  $value = AddText $stack 'ValueText' ''
  $hint = New-Object Windows.Controls.TextBlock -Property @{ FontSize = 13; Margin = '5,2,5,0'; Height = 36; TextWrapping = 'Wrap'; TextAlignment = 'Center'; Foreground = $window.Resources['Lavender'] }
  [void]$stack.Children.Add($hint)
  $b = New-Object Windows.Controls.Button -Property @{ Content = $stack; Tag = $kind; Style = $window.Resources['Square']; Margin = '6,0' }
  [void]$ui.Cells.Children.Add($b)
  $cells[$kind] = @{ Button = $b; Value = $value; Hint = $hint }
}
# The steps, like innings. make-game-files.sh starts 0, 1 and 4; the lines of the builder start 2 and 3 (TakeLine)
$innings = @(foreach ($name in 'TOOLS', 'MERGE', 'PACK', 'GRAPHICS', 'FINISH') {
  $stack = New-Object Windows.Controls.StackPanel -Property @{ VerticalAlignment = 'Center' }
  [void](AddText $stack 'LabelText' $name)
  $value = AddText $stack 'ValueText' ''
  $value.FontSize = 40
  $edge = New-Object Windows.Controls.Border -Property @{ Child = $stack; BorderBrush = $window.Resources['Line']; BorderThickness = $(if ($name -eq 'FINISH') { '0' } else { '0,0,2,0' }) }
  [void]$ui.Innings.Children.Add($edge)
  @{ Value = $value; Edge = $edge }
})

# ---------- What it shows ----------
$files = @{ Game = ''; Update = ''; Keys = ''; Firmware = '' }   # (the firmware: a .zip, or the folder of its .nca files)
$how = @{ Keys = 'Copy'; Firmware = 'Copy' }   # what goes into the folder for the device: Copy, Move or Leave (AskHow)
if (Test-Path -LiteralPath $Memo) {
  foreach ($line in [IO.File]::ReadAllLines($Memo)) {
    $name, $path = $line -split '=', 2
    if ($path -and $files.ContainsKey($name) -and (Test-Path -LiteralPath $path)) { $files[$name] = $path }
    if ($name -match '^(Keys|Firmware)How$' -and $path -in 'Copy', 'Move', 'Leave') { $how[$Matches[1]] = $path }
  }
}
$script:job = $null; $script:ubuntu = HaveUbuntu
$script:step = -1; $script:share = ''   # the step at work (-1: none, 5: all done) and how far it is
$script:ready = ''; $script:why = ''; $script:version = ''; $script:restart = $false
$script:nup = ''; $script:gone = $false   # the .nup that passed its check in this run; whether the person's files went to the Recycle Bin
$script:lacks = @()   # what the finished folder does not have
$script:moved = @{}   # the kept file of each that was to be moved, compared with the original (##MOVED)

# A picked file's name for its cell, two lines at most: a long one loses its middle, because the start says the game and the end the version
function ShortName([string]$path) {
  $name = Split-Path -Leaf $path
  if ($name.Length -le 36) { return $name }
  return $name.Substring(0, 18).TrimEnd() + '...' + $name.Substring($name.Length - 15)
}
function Refresh {
  $busy = $null -ne $script:job
  foreach ($kind in 'Ubuntu', 'Game', 'Update', 'Keys', 'Firmware') {
    $have = $(if ($kind -eq 'Ubuntu') { $script:ubuntu } else { [bool]$files[$kind] })
    $c = $cells[$kind]
    $c.Value.Text = $(if ($kind -eq 'Update' -and $have -and $script:version) { $script:version } elseif ($have) { 'READY' } else { '--' })
    $c.Value.Foreground = $window.Resources[$(if ($have) { 'Mint' } else { 'Off' })]
    $c.Hint.Text = $(if ($kind -eq 'Ubuntu') { if ($have) { 'Installed' } else { 'Install' } } elseif ($have) { ShortName $files[$kind] } elseif ($kind -eq 'Update') { 'If separate' } else { 'Choose' })
    $c.Button.IsHitTestVisible = $c.Button.Focusable = -not $busy -and ($kind -ne 'Ubuntu' -or -not $have)
    $c.Button.ToolTip = $(if ($kind -ne 'Ubuntu' -and $have) { "$($files[$kind])`nClick to choose another" })
    [Windows.Controls.ToolTipService]::SetIsEnabled($c.Button, $true)
  }
  for ($k = 0; $k -lt $innings.Count; $k++) {
    $now = $busy -and $k -eq $script:step
    $innings[$k].Value.Text = $(if ($now) { if ($script:share) { $script:share } else { '...' } } elseif ($k -lt $script:step) { 'OK' } else { '-' })
    $innings[$k].Value.Foreground = $window.Resources[$(if ($now) { 'Amber' } elseif ($k -lt $script:step) { 'Mint' } else { 'Off' })]
    $innings[$k].Edge.Background = $(if ($now) { Paint '#1A2012' })
  }
  $made = $files['Game'] -like '*.nup'   # a .nup made before holds the update and needs no keys
  $chosen = $files['Game'] -and ($made -or $files['Keys'])   # (.Keys would be read as the table's own)
  $ui.Now.Text, $ui.Note.Text = $(
    if ($busy) { ('GETTING THE TOOLS', $(if ($files['Update']) { 'MERGING GAME AND UPDATE' } else { 'READING YOUR GAME' }), 'PACKING THE GAME', 'PREPARING GRAPHICS', 'FINISHING')[$script:step]; 'Keep this window open. The first time takes long. You can stop and go on later.' }
    elseif ($script:ready) { 'DONE'; 'Copy the folder "Sunflower Roms" to your device. ' + $(if ($script:lacks) { "Not in it: $($script:lacks -join ', '). Never share this folder." } else { 'Everything is in it, with your keys: never share it.' }) + $(if ($script:gone) { ' Your game and update are in the Recycle Bin.' }) }
    elseif ($script:why) { 'STOPPED'; $script:why }
    elseif ($script:restart) { 'RESTART WINDOWS'; 'Then open this file again. If a black window asks for a user name and a password, choose them.' }
    elseif (-not $script:ubuntu) { 'INSTALL UBUNTU'; 'It runs inside Windows and is needed once. Windows asks for your permission.' }
    elseif (-not $chosen) { 'CHOOSE YOUR FILES'; 'Your own game, update, keys and firmware. They are only read, and nothing is uploaded.' }
    elseif (-not $files['Firmware']) { 'READY TO START'; 'Without your firmware the folder is not complete. You can choose it now, or add it on the device.' }
    else { 'READY TO START'; 'One folder will hold all your device needs. Your files are only read, and nothing is uploaded.' })
  $ui.MainButton.Content = $(if ($busy) { 'STOP FOR NOW' } elseif ($script:ubuntu) { 'MAKE THE GAME FILES' } else { 'INSTALL UBUNTU' })
  $ui.MainButton.IsEnabled = [bool]($busy -or -not $script:ubuntu -or $chosen)
  $ui.OpenButton.IsEnabled = [bool]$script:ready -and -not $busy
  $ui.BinBox.IsEnabled = -not $busy -and -not $made
  if ($made) { $ui.BinBox.IsChecked = $false }
}
function Advance([int]$step) { if ($step -gt $script:step) { $script:step = $step; $script:share = ''; Fill $Parts[$step] } }
function Share([double]$done, [double]$all) {
  if ($all -le 0) { return }
  $script:share = '{0}%' -f [Math]::Min(99, [Math]::Floor(100 * $done / $all))
  Fill ($Parts[$script:step] + ($Parts[$script:step + 1] - $Parts[$script:step]) * [Math]::Min(1.0, $done / $all))   # (1.0: with a plain 1 PowerShell rounds the share)
}
$script:counting = $false   # the log's last line is a count: the next count takes its place
function Say([string]$line, [bool]$count) {
  $text = $ui.Log.Text
  if ($script:counting -and $count) { $text = $text.Substring(0, $text.LastIndexOf("`n", [Math]::Max(0, $text.Length - 2)) + 1) }
  if ($text.Length -gt 60000) { $text = $text.Substring($text.IndexOf("`n", 20000) + 1) }
  $script:counting = $count
  $ui.Log.Text = "$text$line`n"
  $ui.Log.ScrollToEnd()
}
function TakeLine([string]$line) {
  switch -Regex -CaseSensitive ($line) {
    '^##STEP (\d)' { Advance ([int]$Matches[1]); return }
    '^##STOP (.*)' { $script:why = $Matches[1] -replace '^\[RED\] ', ''; return }
    '^##MOVED (\w+) (.*)' { $script:moved[$Matches[1]] = $Matches[2]; return }
    '^##LACKS (.*)' { $script:lacks += $Matches[1]; return }
    '^##CHECKED (.*)' { $script:nup = $Matches[1]; return }
    '^##DONE (.*)' { $script:ready = $Matches[1]; Advance 5; return }
    '^\s*$' { return }
    '0x80370102|HCS_E_HYPERV_NOT_INSTALLED' { $script:why = 'Virtualization is off on this PC. Turn it on in its BIOS settings, then try again.'; break }
    '^  update v(\d+): .*\(chosen\)$' { $script:version = '1.0.{0}' -f [Math]::Floor([int]$Matches[1] / 65536); break }
    '^shaders: splitting|^  .*: rewriting |^stage: ' { Advance 2; break }
    '^shaders: building the ' { Advance 3; break }
    '^\s*\[ *[\d.]+s\] .* (\d+) / (\d+) MiB' { if ($script:step -eq 1) { Share $Matches[1] $Matches[2] }; Say $line.Trim() $true; return }
    '^progress: (\d+)/(\d+)' { if ($script:step -eq 2) { Share $Matches[1] $Matches[2] }; Say "reading the graphics: $($Matches[1]) of $($Matches[2])" $true; return }
    '^progress (\d+) (\d+) code' { if ($script:step -eq 2) { Share $Matches[1] $Matches[2] }; return }
    '^progress (\d+) (\d+) ' { if ($script:step -eq 3) { Share $Matches[1] $Matches[2] }; Say "preparing the graphics: $($Matches[1]) of $($Matches[2])" $true; return }
  }
  Say $line $false
}

# ---------- What it does ----------
$choose = {
  $kind = [string]$this.Tag
  if ($kind -eq 'Ubuntu') { InstallUbuntu; Refresh; return }
  $ask = New-Object Microsoft.Win32.OpenFileDialog -Property @{
    Title = @{ Game = 'Choose your game'; Update = 'Choose your update'; Keys = 'Choose your prod.keys'; Firmware = 'Choose your firmware: its .zip, or any one file in its folder' }[$kind]
    Filter = $(if ($kind -eq 'Keys') { 'prod.keys|*.keys|All files|*.*' } elseif ($kind -eq 'Firmware') { 'Firmware (.zip, or a file in its folder)|*.zip;*.nca;00|All files|*.*' } else { 'Switch games (*.nsp, *.xci, *.nsz, *.xcz, *.nup)|*.nsp;*.xci;*.nsz;*.xcz;*.nup' })
  }
  if (-not $ask.ShowDialog($window)) { return }
  $path = $ask.FileName
  if ($kind -eq 'Firmware' -and -not ($path = FirmwareOf $path)) {
    [void][Windows.MessageBox]::Show($window, 'This is no firmware. Choose its .zip, or any one of the .nca files in its folder.', $window.Title, 'OK', 'Information'); return
  }
  Pick $kind $path
}
# The firmware a picked file stands for: the .zip itself, or the folder with the .nca files (each may be a folder that holds a file 00); '' when it is none
function FirmwareOf([string]$path) {
  if ($path -like '*.zip') { return $path }
  $folder = Split-Path -LiteralPath $path
  if ($folder -like '*.nca') { $folder = Split-Path -LiteralPath $folder }
  if (@(Get-ChildItem -LiteralPath $folder | Where-Object { $_.Name -like '*.nca' } | Select-Object -First 1)) { return $folder }
  return ''
}
function Pick([string]$kind, [string]$path) {
  if ($kind -eq 'Game' -and $path -ne $files.Game) { $files.Update = '' }   # another game: the last one's update isn't its
  $files[$kind] = $path
  $script:why = ''; $script:ready = ''; $script:version = ''; $script:step = -1; $script:fill = 1.0
  Save; Refresh
}
function Save {   # (without the mark that Set-Content puts at the start of a UTF-8 file)
  [IO.File]::WriteAllLines($Memo, [string[]]@(
    $files.GetEnumerator() | ForEach-Object { "$($_.Key)=$($_.Value)" }
    $how.GetEnumerator() | ForEach-Object { "$($_.Key)How=$($_.Value)" }
    "Bin=$([int][bool]$ui.BinBox.IsChecked)"))
}
# The person's game and update files, to the Recycle Bin: only after a run that ended well and whose .nup passed its check (TakeLine), and only the files
# picked here. The keys stay. The .nup takes their place as the game, so a later run needs none of them
function Bin-Files {
  try {
    foreach ($path in @($files['Game'], $files['Update']) | Where-Object { $_ } | Select-Object -Unique) { ToBin $path }
    $script:gone = $true
  } catch { Say "a file could not go to the Recycle Bin: $($_.Exception.Message)" $false; return }
  $files['Game'] = $script:nup; $files['Update'] = ''; $ui.BinBox.IsChecked = $false; Save
}
# The originals of the keys and the firmware that were moved: after a run that ended well, and only those that Ubuntu compared with the kept file
function Bin-Moved {
  foreach ($kind in 'Keys', 'Firmware') {
    if ($how[$kind] -ne 'Move' -or -not $script:moved[$kind]) { continue }
    try { ToBin $files[$kind]; $files[$kind] = $script:moved[$kind] } catch { Say "an original could not go to the Recycle Bin: $($_.Exception.Message)" $false }
  }
  Save
}
function ToBin([string]$path) {   # a file, or a firmware folder's .nca files: whatever else lies in that folder stays
  Add-Type -AssemblyName Microsoft.VisualBasic
  $bin = [Microsoft.VisualBasic.FileIO.FileSystem]
  if (-not (Test-Path -LiteralPath $path -PathType Container)) { $bin::DeleteFile($path, 'OnlyErrorDialogs', 'SendToRecycleBin'); return }
  foreach ($nca in @(Get-ChildItem -LiteralPath $path | Where-Object { $_.Name -like '*.nca' })) {
    if ($nca.PSIsContainer) { $bin::DeleteDirectory($nca.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin') } else { $bin::DeleteFile($nca.FullName, 'OnlyErrorDialogs', 'SendToRecycleBin') }
  }
}
# The question before a start: are the keys and the firmware to be copied into the folder for the device, moved there, or left out?
function NewHow {
  $ask = [Windows.Markup.XamlReader]::Parse($Question)
  $ask.Resources.MergedDictionaries.Add($window.Resources)
  $rows = $ask.FindName('Rows')
  foreach ($kind in 'Keys', 'Firmware' | Where-Object { $files[$_] }) {
    $row = New-Object Windows.Controls.StackPanel -Property @{ Orientation = 'Horizontal'; Margin = '0,0,0,12' }
    $label = AddText $row 'LabelText' $(if ($kind -eq 'Keys') { 'PROD.KEYS' } else { 'FIRMWARE' })
    $label.Width = 120; $label.VerticalAlignment = 'Center'
    foreach ($choice in 'Copy', 'Move', 'Leave') {
      [void]$row.Children.Add((New-Object Windows.Controls.RadioButton -Property @{
        Content = $(if ($choice -eq 'Leave') { 'LEAVE OUT' } else { $choice.ToUpper() }); Tag = "$kind $choice"; GroupName = $kind
        IsChecked = $how[$kind] -eq $choice; Style = $window.Resources['Choice'] }))
    }
    [void]$rows.Children.Add($row)
  }
  $ask.FindName('Start').Add_Click({ $ask.DialogResult = $true }.GetNewClosure())
  return $ask
}
function TakeHow($ask) {   # its answers
  foreach ($row in $ask.FindName('Rows').Children) { foreach ($c in $row.Children) { if ($c -is [Windows.Controls.RadioButton] -and $c.IsChecked) { $kind, $choice = $c.Tag -split ' '; $how[$kind] = $choice } } }
}
function AskHow {
  if (-not $files['Keys'] -and -not $files['Firmware']) { return $true }
  $ask = NewHow
  $ask.Owner = $window
  if (-not $ask.ShowDialog()) { return $false }
  TakeHow $ask
  return $true
}
function InstallUbuntu {
  $script:why = ''; $script:restart = $false
  if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { $script:why = 'This Windows is too old for Ubuntu. Run Windows Update, then open this file again.'; return }
  try { $run = Start-Process wsl.exe -ArgumentList "--install -d $Distro" -Verb RunAs -Wait -PassThru }
  catch { $script:why = 'Windows did not get the permission, so nothing was installed.'; return }
  $script:ubuntu = HaveUbuntu
  if ($script:ubuntu) { return }
  if ($run.ExitCode) { $script:why = 'Ubuntu could not be installed. Check the internet connection, run Windows Update and try again.' }
  else { $script:restart = $true }   # Windows turned WSL on: Ubuntu comes after the restart
}
function Start-Work {
  [IO.File]::WriteAllText((Join-Path $State 'make-game-files.sh'), ($Linux -replace "`r", '') + "`n")
  $ui.Log.Text = ''; $script:counting = $false; $script:ready = ''; $script:why = ''; $script:step = 0; $script:fill = 0.0; $script:share = ''; $script:version = ''; $script:nup = ''; $script:gone = $false; $script:lacks = @(); $script:moved = @{}
  Save
  $script:job = Start-Job -ScriptBlock $Behind -ArgumentList $Distro, $State
}
function Stop-Work {
  # (not Start-Process: it reads a bracket in the folder's name as a pattern)
  $end = New-Object Diagnostics.ProcessStartInfo -Property @{ FileName = (Get-Command wsl.exe).Source; Arguments = "-d $Distro -- bash make-game-files.sh stop"; WorkingDirectory = $State; UseShellExecute = $false; CreateNoWindow = $true }
  [void][Diagnostics.Process]::Start($end).WaitForExit(20000)
  Stop-Job $script:job; Remove-Job $script:job -Force; $script:job = $null
  $script:why = 'Start again when you like: it uses what is finished.'
}
function Read-Work {
  $over = $script:job.State -ne 'Running'
  foreach ($line in @(Receive-Job $script:job -ErrorAction SilentlyContinue)) { TakeLine "$line" }
  if ($over) {
    Remove-Job $script:job -Force; $script:job = $null
    if ($script:ready) { Bin-Moved; if ($script:nup -and $ui.BinBox.IsChecked) { Bin-Files } }
    if (-not $script:ready -and -not $script:why) { $script:why = 'The reason is in the last lines below. Starting again uses what is finished.' }
  }
  Refresh
}
foreach ($c in $cells.Values) { $c.Button.Add_Click($choose) }
$ui.MainButton.Add_Click({
  if ($script:job) { Stop-Work } elseif (-not $script:ubuntu) { InstallUbuntu } elseif (AskHow) { Start-Work }
  Refresh
})
$ui.BinBox.Add_Click({
  if (-not $ui.BinBox.IsChecked) { return }
  $answer = [Windows.MessageBox]::Show($window, "When everything is done and the finished .nup passed its check, your game and update files go to the Recycle Bin. Your prod.keys stay.`n`nWindows deletes files that are too big for the Recycle Bin at once. If these are your only copies, keep a copy first.`n`nTurn this on?", $window.Title, 'YesNo', 'Warning', 'No')
  $ui.BinBox.IsChecked = $answer -eq 'Yes'
})
$ui.OpenButton.Add_Click({ Start-Process explorer.exe -ArgumentList "`"$($script:ready)`"" })
$ui.Header.Add_MouseLeftButtonDown({ $window.DragMove() })
$ui.SmallButton.Add_Click({ $window.WindowState = 'Minimized' })
$ui.CloseButton.Add_Click({ $window.Close() })
$window.Add_Closing({
  if (-not $script:job) { return }
  $answer = [Windows.MessageBox]::Show($window, 'Still working. Stop and close? Starting again later uses what is finished.', $window.Title, 'YesNo')
  if ($answer -eq 'Yes') { Stop-Work } else { $_.Cancel = $true }
})
$timer = New-Object Windows.Threading.DispatcherTimer -Property @{ Interval = [TimeSpan]::FromMilliseconds(100) }
$timer.Add_Tick({
  $script:beat++
  if ($window.WindowState -ne 'Minimized') { Drift; Glow }
  if ($script:job -and $script:beat % 4 -eq 0) { Read-Work }
})
$timer.Start()
Refresh
[void]$window.ShowDialog()
$timer.Stop()
