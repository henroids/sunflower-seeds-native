# Checks MLB-The-Show-Setup.cmd on a real Windows (.github/workflows/installer.yml), in Windows PowerShell 5.1:
#   1. every state of the window is drawn into <out>\*.png, and a run from start to end goes through the window's own code, with a stand-in for wsl.exe
#   2. the file opens its window when it is started as a double-click starts it
# The pictures are also in the log, as base64: scripts/build_installer.py --pictures <log> <folder> takes them out
param([Parameter(Mandatory)][string]$Out)
$ErrorActionPreference = 'Stop'
$cmd = Join-Path (Split-Path $PSScriptRoot) 'MLB-The-Show-Setup.cmd'
New-Item -ItemType Directory -Force $Out | Out-Null
function Check([bool]$ok, [string]$what) { if (-not $ok) { throw "failed: $what" }; "ok: $what" }

# The stand-in: knows the distribution, and answers a run with the builder's lines
$bin = Join-Path $env:TEMP 'standin'; New-Item -ItemType Directory -Force $bin | Out-Null
Add-Type -OutputType ConsoleApplication -OutputAssembly "$bin\wsl.exe" -TypeDefinition @'
using System; using System.IO; using System.Text; using System.Threading;
class P { static int Main(string[] a) {
  string all = string.Join(" ", a);
  if (all == "-l -q") { var o = Console.OpenStandardOutput(); var b = Encoding.Unicode.GetBytes("Ubuntu-24.04\r\n"); o.Write(b, 0, b.Length); return 0; }
  File.AppendAllText(Environment.GetEnvironmentVariable("STANDIN_LOG"), Environment.CurrentDirectory + "|" + all + "\n");
  if (all.EndsWith(" tools") || all.EndsWith(" stop")) return 0;
  foreach (var l in File.ReadAllLines(Environment.GetEnvironmentVariable("STANDIN_LINES"))) { Console.WriteLine(l); Thread.Sleep(30); }
  return 0; } }
'@
$env:PATH = "$bin;$env:PATH"; $env:STANDIN_LOG = "$bin\calls.txt"; $env:STANDIN_LINES = "$bin\lines.txt"
Set-Content $env:STANDIN_LOG ''
$env:LOCALAPPDATA = Join-Path $env:TEMP "It's new (1)"; New-Item -ItemType Directory -Force $env:LOCALAPPDATA | Out-Null

# The window's own code, without the line that waits for the person
$text = [IO.File]::ReadAllText($cmd)
$text = $text.Substring($text.IndexOf('#' + 'WINDOW'))
$last = "[void]`$window.ShowDialog()"
Check ($text.Contains($last)) 'the script ends by showing the window'
. ([ScriptBlock]::Create($text.Substring(0, $text.LastIndexOf($last))))
$window.Show()
function Settle([int]$ms = 150) {
  $f = New-Object Windows.Threading.DispatcherFrame
  $t = New-Object Windows.Threading.DispatcherTimer -Property @{ Interval = [TimeSpan]::FromMilliseconds($ms) }
  $t.Add_Tick({ $f.Continue = $false }); $t.Start(); [Windows.Threading.Dispatcher]::PushFrame($f); $t.Stop()
}
function Shot([string]$name, $of = $window) {
  Settle
  $r = New-Object Windows.Media.Imaging.RenderTargetBitmap -ArgumentList ([int]$of.ActualWidth), ([int]$of.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
  $r.Render($of)
  $e = New-Object Windows.Media.Imaging.PngBitmapEncoder; $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($r))
  $s = [IO.File]::Create("$Out\$name.png"); $e.Save($s); $s.Close()
  $data = [Convert]::ToBase64String([IO.File]::ReadAllBytes("$Out\$name.png"))
  for ($k = 0; $k -lt $data.Length; $k += 4000) { "picture|$name|$($data.Substring($k, [Math]::Min(4000, $data.Length - $k)))" }
}
function Press($button) { $button.RaiseEvent((New-Object Windows.RoutedEventArgs -ArgumentList ([Windows.Controls.Primitives.ButtonBase]::ClickEvent))) }
foreach ($font in 'Pixel', 'Led', 'Sans') {
  $g = $null
  $ok = (New-Object Windows.Media.Typeface -ArgumentList $window.Resources[$font], 'Normal', 'Normal', 'Normal').TryGetGlyphTypeface([ref]$g)
  Check ($ok -and "$($g.FontUri)" -like 'file:*look*') "the $font font is the app's ($($g.FontUri))"
}
Check $script:ubuntu 'Ubuntu is found'
$script:ubuntu = $false; Refresh; Check $cells.Ubuntu.Button.IsHitTestVisible 'without Ubuntu, its cell can be clicked'; Shot '1 no Ubuntu'
$script:ubuntu = $true; Refresh; Check (-not $ui.MainButton.IsEnabled) 'nothing starts without the files'; Shot '2 no files'
$d = Join-Path $env:TEMP 'picks'; New-Item -ItemType Directory -Force $d | Out-Null
foreach ($n in 'Game', 'Update', 'Keys') { $f = "$d\MLB (USA) & [$n] it's.nsp"; Set-Content -LiteralPath $f x; Pick $n $f }
Check $ui.MainButton.IsEnabled 'it can start without the firmware'
$fw = "$d\My [fw] 1"; New-Item -ItemType Directory -Force "$fw\a.nca", "$d\none" | Out-Null; foreach ($f in "$fw\a.nca\00", "$fw\b.nca", "$d\none\x.txt") { Set-Content -LiteralPath $f x }
Check ((FirmwareOf "$fw\b.nca") -eq $fw -and (FirmwareOf "$fw\a.nca\00") -eq $fw -and (FirmwareOf 'C:\f.zip') -eq 'C:\f.zip' -and -not (FirmwareOf "$d\none\x.txt")) 'it knows a firmware by its files'
Pick 'Firmware' $fw; Shot '3 ready'
Check ($cells.Game.Hint.Text -eq "MLB (USA) & [Game] it's.nsp" -and $cells.Firmware.Hint.Text -eq 'My [fw] 1' -and $cells.Game.Button.ToolTip -like "$d\*") 'each cell names its file'
$was = $files.Clone()   # the picture for the pages, with names as people have them
$files['Game'] = 'C:\Switch\MLB The Show 26 [0100AA7024094000][v0].nsp'; $files['Update'] = 'C:\Switch\MLB The Show 26 [0100AA7024094800][v1245184].nsp'
$files['Keys'] = 'C:\Switch\prod.keys'; $files['Firmware'] = 'C:\Switch\Firmware.zip'; Refresh; Shot '0 for the pages'
Check ($cells.Update.Hint.Text -like 'MLB The Show 26*1245184].nsp') 'a long name keeps its start and its version'
foreach ($k in 'Game', 'Update', 'Keys', 'Firmware') { $files[$k] = $was[$k] }; Refresh
$q = NewHow; $q.Show(); Shot '3b question' $q
$c = @($q.FindName('Rows').Children | ForEach-Object { $_.Children } | Where-Object { $_ -is [Windows.Controls.RadioButton] })
Check (($c | Where-Object IsChecked | ForEach-Object Tag) -join ',' -eq 'Keys Copy,Firmware Copy') 'it asks, and Copy is the start'
($c | Where-Object Tag -eq 'Firmware Leave').IsChecked = $true; TakeHow $q; $q.Close(); Save
Check ([IO.File]::ReadAllText($Memo).Contains('FirmwareHow=Leave') -and [IO.File]::ReadAllText($Memo).Contains('KeysHow=Copy')) 'the answer reaches Ubuntu'
$how['Firmware'] = 'Copy'
function AskHow { return $true }   # (from here on nobody is there to answer)

$lines = @('getting the latest tools', '##STEP 1', '+ nximport_cli probe', '  update v1245184: /mnt/c/x.nsp  (chosen)',
  '  [   3.1s] romfs                          6400 / 25600 MiB', '  [   9.1s] romfs                          12800 / 25600 MiB',
  'shaders: splitting the shaders out of x', 'progress: 100/400', 'progress: 300/400', 'shaders: building the Vulkan library x', 'progress 18204 29360 translate')
[IO.File]::WriteAllLines($env:STANDIN_LINES, [string[]]($lines + @('') * 200))
Press $ui.MainButton
foreach ($i in 1..60) { Settle 250; if ($script:step -eq 3 -and $script:share) { break } }
Check ($script:step -eq 3 -and $script:share -eq '62%') "it follows the work (step $($script:step), $($script:share))"
Check ($script:version -eq '1.0.19') 'it reads the update'
Check (($ui.Log.Text -split "`n" | Where-Object { $_ -like '*MiB' }).Count -eq 1) 'a count takes one line'
Settle 4000; Shot '4 at work'
Check ([Math]::Abs($script:lit - 0.76) -lt 0.01 -and $ui.Logo.Clip.Rect.Top -gt 30) "the seed is lit as far as the whole job ($($script:lit))"
Share 1 100; Check ($script:fill -gt 0.75) 'the seed never goes back'
Press $ui.MainButton; Check ($null -eq $script:job) 'it stops'; Shot '5 stopped'
[IO.File]::WriteAllLines($env:STANDIN_LINES, [string[]]($lines + '##STEP 4' + '##DONE \\wsl.localhost\Ubuntu-24.04\home\me\MLB The Show\Copy to your device'))
Press $ui.MainButton
foreach ($i in 1..80) { Settle 250; if (-not $script:job) { break } }
Check ($script:ready -like '\\wsl.localhost\*' -and $ui.OpenButton.IsEnabled) 'it ends with the files'; Settle 4000; Check ($script:lit -eq 1) 'the seed is full at the end'; Shot '6 done'

# The person's files: they stay without the tick, without the check and after a stopped run, and go only when all three are there
function Run-Lines([string[]]$l) {
  [IO.File]::WriteAllLines($env:STANDIN_LINES, $l); Press $ui.MainButton
  foreach ($i in 1..80) { Settle 250; if (-not $script:job) { break } }
}
function Here { return @('Game', 'Update', 'Keys' | Where-Object { Test-Path -LiteralPath "$d\MLB (USA) & [$_] it's.nsp" }) -join ' ' }
$end = '##DONE \\wsl.localhost\Ubuntu-24.04\home\me\send'; $good = '##CHECKED \\wsl.localhost\Ubuntu-24.04\home\me\MLB 26.nup'
Run-Lines @('##LACKS the app', $good, $end); Check ((Here) -eq 'Game Update Keys') 'without the tick the files stay'
Check ($ui.Note.Text -like '*Not in it: the app.*') 'it names what is missing'; Shot '9 not all'
$ui.BinBox.IsChecked = $true
Run-Lines @($end); Check ((Here) -eq 'Game Update Keys') 'without the check the files stay'
Run-Lines @($good, '##STOP no'); Check ((Here) -eq 'Game Update Keys') 'after a stopped run the files stay'
Check ([IO.File]::ReadAllText($Memo).Contains('Bin=1')) 'Ubuntu is told to check'
Run-Lines @($good, $end); Check ((Here) -eq 'Keys') 'ticked, checked and done: the game and the update are gone, the keys stay'; Shot '8 in the bin'
Check ($files['Game'] -like '*MLB 26.nup' -and -not $files['Update'] -and $ui.MainButton.IsEnabled -and -not $ui.BinBox.IsChecked) 'the .nup is the game now'
$bin = (New-Object -ComObject Shell.Application).Namespace(10).Items() | Where-Object { $_.Name -like 'MLB (USA)*' }
Check (@($bin).Count -eq 2) 'both are in the Recycle Bin'
foreach ($n in 'Game', 'Update', 'Keys') { $f = "$d\MLB (USA) & [$n] it's.nsp"; Set-Content -LiteralPath $f x; Pick $n $f }

# Moving the keys and the firmware: the originals go only when it was chosen, Ubuntu compared them and the run ended well; what else lies beside the firmware stays
function Own { return "$(Test-Path -LiteralPath "$d\MLB (USA) & [Keys] it's.nsp") $(@(Get-ChildItem -LiteralPath $fw).Count)" }
Set-Content -LiteralPath "$fw\holiday.jpg" x
$to = '\\wsl.localhost\Ubuntu-24.04\home\me\Your files'; $did = "##MOVED Keys $to\prod.keys", "##MOVED Firmware $to\firmware"
Run-Lines ($did + $end); Check ((Own) -eq 'True 3') 'copied: the originals stay'
$how['Keys'] = $how['Firmware'] = 'Move'
Run-Lines @($end); Check ((Own) -eq 'True 3') 'not compared: the originals stay'
Run-Lines ($did + '##STOP no'); Check ((Own) -eq 'True 3') 'stopped: the originals stay'
Run-Lines ($did + $end); Check ((Own) -eq 'False 1' -and (Test-Path -LiteralPath "$fw\holiday.jpg")) 'moved: the keys and the .nca files are gone, the picture beside them stays'
Check ($files['Keys'] -eq "$to\prod.keys" -and $files['Firmware'] -eq "$to\firmware") 'the kept files are picked for the next time'
$f = "$d\MLB (USA) & [Keys] it's.nsp"; Set-Content -LiteralPath $f x; Pick 'Keys' $f; $how['Keys'] = $how['Firmware'] = 'Copy'
[IO.File]::WriteAllLines($env:STANDIN_LINES, [string[]]@('##STEP 1', "##STOP This update isn't supported. The app needs update 1.0.19."))
Press $ui.MainButton
foreach ($i in 1..80) { Settle 250; if (-not $script:job) { break } }
Check ($script:why -like 'This update*') 'it says why it stopped'; Shot '7 refused'
TakeLine 'Error code: Wsl/Service/CreateInstance/CreateVm/HCS/0x80370102'; Check ($script:why -like 'Virtualization*') 'it knows when virtualization is off'
$calls = Get-Content $env:STANDIN_LOG | Where-Object { $_ }
# (its end only: Windows gives the user's folder a short and a long name)
Check (@($calls | Where-Object { $_ -notlike "*\It's new (1)\MLB The Show Setup|*" }).Count -eq 0) "every command runs in the window's own folder"
Check (@($calls | Where-Object { $_ -like '* stop' }).Count -eq 1) 'a stop reaches Ubuntu'
Check ([IO.File]::ReadAllText($Memo).Contains("Game=$d\MLB (USA) & [Game] it's.nsp")) 'the picks are kept as they are'
Check (-not [IO.File]::ReadAllText("$State\make-game-files.sh").Contains("`r")) 'the script for Ubuntu has its line ends'
$timer.Stop(); $window.Close()

# A copy in a folder with a name that is hard to quote
$odd = Join-Path $env:TEMP "My Files (new) & [seeds] it's"
New-Item -ItemType Directory -Force $odd | Out-Null
Copy-Item -LiteralPath $cmd -Destination $odd
# (Start-Process reads the brackets of a folder's name as a pattern)
$p = [Diagnostics.Process]::Start((New-Object Diagnostics.ProcessStartInfo -Property @{ FileName = "$odd\MLB-The-Show-Setup.cmd"; WorkingDirectory = $odd; UseShellExecute = $true }))
$shown = $null
foreach ($i in 1..60) {
  Start-Sleep 1
  $shown = Get-Process powershell -ErrorAction SilentlyContinue | Where-Object MainWindowTitle -eq 'MLB The Show Setup'
  if ($shown -or $p.HasExited) { break }
}
if (-not $shown) { Get-Process | Where-Object MainWindowTitle | Format-Table Name, MainWindowTitle }
Check ([bool]$shown) 'the double-clicked file opens its window'
[void]$shown.CloseMainWindow()
Check ($p.WaitForExit(20000)) 'it closes'
