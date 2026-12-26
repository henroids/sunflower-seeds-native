@echo off
rem MLB The Show Setup: double-click this file on Windows 10 or 11.
rem It makes the game files for Sunflower Seeds from your own game, update and keys. See
rem https://github.com/henroids/sunflower-seeds-native/blob/main/peanuts-docs/players/install-mlb-the-show.md
rem Built from scripts/installer by scripts/build_installer.py.
set "SEEDS_SELF=%~f0"
powershell -NoProfile -STA -ExecutionPolicy Bypass -Command "$t = [IO.File]::ReadAllText($env:SEEDS_SELF); & ([ScriptBlock]::Create($t.Substring($t.IndexOf('#' + 'WINDOW'))))"
if errorlevel 1 pause
exit /b
#WINDOW
# The window of MLB The Show Setup, in the Sunflower Seeds app's look (Scoreboard.java, BulbBoard.java). It runs in the PowerShell that comes with
# Windows (5.1). scripts/build_installer.py puts it, window.xaml, make-game-files.sh and the art into one file, MLB-The-Show-Setup.cmd: change them
# here, then build. The work itself is make-game-files.sh: it runs in Ubuntu inside Windows (WSL), started as a background job. Nothing of the game
# is downloaded or uploaded, and the files you pick are only read, unless you ask for them to go to the Recycle Bin (Bin-Files).
$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = '1'   # wsl.exe's own messages as readable text in the log
$Layout = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="MLB The Show Setup" Width="820" Height="682" WindowStyle="None" ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen"
        Background="#060805" Foreground="#E6EEC6" FontFamily="{DynamicResource Sans}" FontSize="15" UseLayoutRounding="True" SnapsToDevicePixels="True">
  <Window.Resources>
    <!-- Pixel, Led and Sans are the app's fonts (window.ps1) -->
    <SolidColorBrush x:Key="Cell" Color="#0B0F09"/>
    <SolidColorBrush x:Key="Line" Color="#2E3524"/>
    <SolidColorBrush x:Key="Text" Color="#E6EEC6"/>
    <SolidColorBrush x:Key="Label" Color="#8A937A"/>
    <SolidColorBrush x:Key="Mint" Color="#BFF2CC"/>
    <SolidColorBrush x:Key="Lavender" Color="#D9D4F5"/>
    <SolidColorBrush x:Key="Amber" Color="#E9A93F"/>
    <SolidColorBrush x:Key="Off" Color="#555D49"/>
    <Style x:Key="LabelText" TargetType="TextBlock">
      <Setter Property="FontFamily" Value="{DynamicResource Pixel}"/><Setter Property="FontSize" Value="13"/>
      <Setter Property="Foreground" Value="{StaticResource Label}"/><Setter Property="HorizontalAlignment" Value="Center"/>
    </Style>
    <Style x:Key="ValueText" TargetType="TextBlock">
      <Setter Property="FontFamily" Value="{DynamicResource Led}"/><Setter Property="FontSize" Value="34"/>
      <Setter Property="Foreground" Value="{StaticResource Mint}"/><Setter Property="HorizontalAlignment" Value="Center"/>
    </Style>
    <Style x:Key="Square" TargetType="Button">
      <Setter Property="Background" Value="{StaticResource Cell}"/><Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="Foreground" Value="{StaticResource Text}"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="Button">
          <Border x:Name="Edge" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="2">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Edge" Property="BorderBrush" Value="{StaticResource Mint}"/></Trigger>
            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Edge" Property="BorderBrush" Value="{StaticResource Mint}"/></Trigger>
            <Trigger Property="IsPressed" Value="True"><Setter Property="Opacity" Value="0.8"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
    <Style x:Key="Big" TargetType="Button" BasedOn="{StaticResource Square}">
      <Setter Property="FontFamily" Value="{DynamicResource Pixel}"/><Setter Property="FontSize" Value="17"/>
      <Style.Triggers><Trigger Property="IsEnabled" Value="False"><Setter Property="Foreground" Value="{StaticResource Off}"/></Trigger></Style.Triggers>
    </Style>
    <Style x:Key="Main" TargetType="Button" BasedOn="{StaticResource Big}">
      <Style.Triggers><Trigger Property="IsEnabled" Value="True">
        <Setter Property="Background" Value="{StaticResource Mint}"/><Setter Property="BorderBrush" Value="{StaticResource Mint}"/><Setter Property="Foreground" Value="#060805"/>
      </Trigger></Style.Triggers>
    </Style>
    <Style x:Key="Tick" TargetType="CheckBox">
      <Setter Property="Foreground" Value="{StaticResource Text}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="CheckBox">
          <StackPanel Orientation="Horizontal" Background="Transparent">
            <Border x:Name="Edge" Width="20" Height="20" Background="{StaticResource Cell}" BorderBrush="{StaticResource Label}" BorderThickness="2">
              <Rectangle x:Name="Lit" Margin="3" Fill="{StaticResource Mint}" Visibility="Hidden"/>
            </Border>
            <ContentPresenter Margin="10,0,0,0" VerticalAlignment="Center"/>
          </StackPanel>
          <ControlTemplate.Triggers>
            <Trigger Property="IsChecked" Value="True"><Setter TargetName="Lit" Property="Visibility" Value="Visible"/></Trigger>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Edge" Property="BorderBrush" Value="{StaticResource Mint}"/></Trigger>
            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Edge" Property="BorderBrush" Value="{StaticResource Mint}"/></Trigger>
            <Trigger Property="IsEnabled" Value="False"><Setter Property="Foreground" Value="{StaticResource Off}"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
    <Style x:Key="Choice" TargetType="RadioButton">
      <Setter Property="Foreground" Value="{StaticResource Text}"/><Setter Property="Cursor" Value="Hand"/><Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="FontFamily" Value="{DynamicResource Pixel}"/><Setter Property="FontSize" Value="14"/>
      <Setter Property="Template"><Setter.Value>
        <ControlTemplate TargetType="RadioButton">
          <Border x:Name="Edge" Width="134" Height="38" Margin="0,0,10,0" Background="{StaticResource Cell}" BorderBrush="{StaticResource Line}" BorderThickness="2">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <ControlTemplate.Triggers>
            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Edge" Property="BorderBrush" Value="{StaticResource Mint}"/></Trigger>
            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Edge" Property="BorderBrush" Value="{StaticResource Mint}"/></Trigger>
            <Trigger Property="IsChecked" Value="True"><Setter TargetName="Edge" Property="Background" Value="{StaticResource Mint}"/><Setter Property="Foreground" Value="#060805"/></Trigger>
          </ControlTemplate.Triggers>
        </ControlTemplate>
      </Setter.Value></Setter>
    </Style>
    <Style x:Key="Strip" TargetType="Button" BasedOn="{StaticResource Square}">
      <Setter Property="Background" Value="#5A59A6"/><Setter Property="BorderBrush" Value="#5A59A6"/><Setter Property="Width" Value="46"/>
    </Style>
    <Style TargetType="ToolTip">
      <Setter Property="Background" Value="{StaticResource Cell}"/><Setter Property="Foreground" Value="{StaticResource Text}"/>
      <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions><RowDefinition Height="52"/><RowDefinition Height="*"/></Grid.RowDefinitions>
    <Border x:Name="Header" Background="#5A59A6">
      <DockPanel LastChildFill="False">
        <TextBlock DockPanel.Dock="Left" Text="MLB THE SHOW SETUP" FontFamily="{DynamicResource Pixel}" FontSize="22" Foreground="#F4F2FF" VerticalAlignment="Center" Margin="20,0,0,0"/>
        <Button x:Name="CloseButton" DockPanel.Dock="Right" Style="{StaticResource Strip}" ToolTip="Close">
          <Path Data="M0,0 L11,11 M11,0 L0,11" Stroke="#F4F2FF" StrokeThickness="2"/>
        </Button>
        <Button x:Name="SmallButton" DockPanel.Dock="Right" Style="{StaticResource Strip}" ToolTip="Minimize">
          <Path Data="M0,1 L12,1" Stroke="#F4F2FF" StrokeThickness="2"/>
        </Button>
      </DockPanel>
    </Border>
    <Canvas x:Name="Board" Grid.Row="1" ClipToBounds="True" IsHitTestVisible="False"/>
    <Grid Grid.Row="1" Margin="20,14,20,20">
      <Grid.RowDefinitions>
        <RowDefinition Height="118"/><RowDefinition Height="122"/><RowDefinition Height="16"/><RowDefinition Height="98"/><RowDefinition Height="16"/>
        <RowDefinition Height="52"/><RowDefinition Height="42"/><RowDefinition Height="*"/>
      </Grid.RowDefinitions>
      <Grid Width="118" Height="118" HorizontalAlignment="Left" VerticalAlignment="Top" Margin="0,-6,0,0">
        <Image x:Name="DimLogo" Opacity="0.24"/>
        <Image x:Name="Logo"/>
      </Grid>
      <StackPanel Margin="138,6,0,0">
        <TextBlock Text="NOW" Style="{StaticResource LabelText}" HorizontalAlignment="Left"/>
        <TextBlock x:Name="Now" FontFamily="{DynamicResource Led}" FontSize="46" Foreground="{StaticResource Amber}" Margin="0,-4,0,0"/>
        <TextBlock x:Name="Note" TextWrapping="Wrap" FontSize="16" MaxHeight="42" TextTrimming="CharacterEllipsis"/>
      </StackPanel>
      <UniformGrid x:Name="Cells" Grid.Row="1" Rows="1" Margin="-6,0"/>
      <Border Grid.Row="3" Background="{StaticResource Cell}" BorderBrush="{StaticResource Line}" BorderThickness="2">
        <UniformGrid x:Name="Innings" Rows="1"/>
      </Border>
      <Grid Grid.Row="5">
        <Grid.ColumnDefinitions><ColumnDefinition Width="3*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="2*"/></Grid.ColumnDefinitions>
        <Button x:Name="MainButton" Style="{StaticResource Main}"/>
        <Button x:Name="OpenButton" Grid.Column="2" Style="{StaticResource Big}" Content="OPEN THE FILES"/>
      </Grid>
      <CheckBox x:Name="BinBox" Grid.Row="6" Style="{StaticResource Tick}" VerticalAlignment="Center"
                Content="When the new .nup is checked, put my game and update files in the Recycle Bin"/>
      <Border Grid.Row="7" Background="{StaticResource Cell}" BorderBrush="{StaticResource Line}" BorderThickness="2">
        <TextBox x:Name="Log" IsReadOnly="True" IsTabStop="False" Background="Transparent" Foreground="{StaticResource Label}" BorderThickness="0" Padding="10,6"
                 FontFamily="{DynamicResource Led}" FontSize="18" VerticalScrollBarVisibility="Hidden" HorizontalScrollBarVisibility="Hidden"/>
      </Border>
    </Grid>
  </Grid>
</Window>
'@
$Question = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Your keys and firmware" Width="600" SizeToContent="Height" WindowStyle="None" ResizeMode="NoResize" WindowStartupLocation="CenterOwner" ShowInTaskbar="False"
        Background="#0B0F09" Foreground="#E6EEC6" FontFamily="{DynamicResource Sans}" FontSize="15" UseLayoutRounding="True">
  <Border BorderBrush="{DynamicResource Mint}" BorderThickness="2">
    <StackPanel>
      <Border Background="#5A59A6" Padding="18,10"><TextBlock Text="YOUR KEYS AND FIRMWARE" FontFamily="{DynamicResource Pixel}" FontSize="18" Foreground="#F4F2FF"/></Border>
      <StackPanel Margin="20,16,20,20">
        <TextBlock TextWrapping="Wrap" Margin="0,0,0,16" Text="Your device needs them too. Should they be in the folder you copy to it?"/>
        <StackPanel x:Name="Rows"/>
        <TextBlock TextWrapping="Wrap" Foreground="{DynamicResource Label}" FontSize="14" Margin="0,4,0,18">
          <Run Text="Copy: your own files stay where they are."/><LineBreak/>
          <Run Text="Move: when all is done, your own files go to the Recycle Bin. One copy is kept in Ubuntu for the next time."/><LineBreak/>
          <Run Text="Leave out: you add them on your device yourself."/>
        </TextBlock>
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="3*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="2*"/></Grid.ColumnDefinitions>
          <Button x:Name="Start" Style="{DynamicResource Main}" Height="46" Content="START" IsDefault="True"/>
          <Button Grid.Column="2" Style="{DynamicResource Big}" Height="46" Content="BACK" IsCancel="True"/>
        </Grid>
      </StackPanel>
    </StackPanel>
  </Border>
</Window>
'@
$Linux = @'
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
'@
$Art = @'
Silkscreen.ttf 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AHUAYgAuAGMAbwBtAC8AZwBvAG8AZwBsAGUAZgBvAG4AdABzAC8AcwBpAGwAawBzAGMAcgBlAGUAbgApAFMAaQBsAGsAcwBjAHIAZQBlAG4AUgBlAGcAdQBsAGEAcgAxAC4AMAAwADEAOwBVAE4ASwBOADsAUwBpAGwAawBzAGMAcgBlAGUAbgAtAFIAZQBnAHUAbABhAHIAUwBpAGwAawBzAGMAcgBlAGUAbgAgAFIAZQBnAHUAbABhAHIAVgBlAHIAcwBpAG8AbgAgADEALgAwADAAMQA7ACAAdAB0AGYAYQB1AHQAbwBoAGkAbgB0ACAAKAB2ADEALgA4AC4ANAAuADcALQA1AGQANQBiACkAUwBpAGwAawBzAGMAcgBlAGUAbgAtAFIAZQBnAHUAbABhAHIAVABoAGkAcwAgAEYAbwBuAHQAIABTAG8AZgB0AHcAYQByAGUAIABpAHMAIABsAGkAYwBlAG4AcwBlAGQAIAB1AG4AZABlAHIAIAB0AGgAZQAgAFMASQBMACAATwBwAGUAbgAgAEYAbwBuAHQAIABMAGkAYwBlAG4AcwBlACwAIABWAGUAcgBzAGkAbwBuACAAMQAuADEALgAgAFQAaABpAHMAIABsAGkAYwBlAG4AcwBlACAAaQBzACAAYQB2AGEAaQBsAGEAYgBsAGUAIAB3AGkAdABoACAAYQAgAEYAQQBRACAAYQB0ADoAIABoAHQAdABwAHMAOgAvAC8AcwBjAHIAaQBwAHQAcwAuAHMAaQBsAC4AbwByAGcALwBPAEYATABoAHQAdABwAHMAOgAvAC8AcwBjAHIAaQBwAHQAcwAuAHMAaQBsAC4AbwByAGcALwBPAEYATAADAAAAAAAA/5wAMgAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAf//AA8AAQAAAAwAAAAAAAAAAgACAAEAIwABACUANAABAAEAAAAKABwAHgABREZMVAAIAAQAAAAA//8AAAAAAAAAAQAAAAoAHAAeAAFERkxUAAgABAAAAAD//wAAAAAAAA==
SpaceGrotesk.ttf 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
VT323.ttf AAEAAAAOAIAAAwBgR0RFRgBwAIwAAFlgAAAAHEdQT1NEdkx1AABZfAAAACBHU1VCuPq49AAAWZwAAAAqT1MvMmauZ0gAAAFoAAAAYGNtYXAIGgdSAAADTAAAAKZnYXNwAAAAEAAAWVgAAAAIZ2x5Zk75CCEAAAS4AABRomhlYWQaX49EAAAA7AAAADZoaGVhA3IBTgAAASQAAAAkaG10eJYBFK8AAAHIAAABhGxvY2ENHiJ1AAAD9AAAAMRtYXhwAGkAvgAAAUgAAAAgbmFtZTqyXHAAAFZcAAAC3HBvc3T/hwAzAABZOAAAACAAAQAAAAIAAPndizpfDzz1AAMD6AAAAADTom6rAAAAAOdU3dX+5P9gAWwCgAAAAAcAAgAAAAAAAAABAAADIP84AAABkP7kACQBbAABAAAAAAAAAAAAAAAAAAAAYQABAAAAYQCoAAUAFAABAAEAAAAAAAAAAAAAAAAAAQABAAQBkAGQAAUAAAKKAlgAAABLAooCWAAAAV4AMgDwAAAAAAUJAAAAAAAAAAAAAQAAAAAAAAAAAAAAAFVLV04AwAAgAH4DIP84AAAEEADwAAAAAQAAAAABkAIwAAAAIAADAZAAAAGQAAABkAAkAZAAJAGQACQBkAAkAZAATAGQAEwBkAAkAZAAJAGQAGABkAAkAZAAJAGQAEwBkAAkAZAAJAGQACQBkAAkAZAAJAGQACQBkAAkAZAAJAGQACQBkAAkAZAAJAGQACQBkAAkAZAAOAGQACQBkAAkAZAAJAGQACQBkAAkAZAATAGQACQBkAAkAZAATAGQAEwBkAAkAZAATAGQACQBkAAkAZAAJAGQACQBkAAkAZAAJAGQADgBkAAkAZAAJAGQACQBkAAkAZAAOAGQABoBkAA4AZAAQgGQAEwBkAA4AZAAOAGQACQBkAA4AZAAMwGQADgBkABCAZAAMwGQADgBkAAkAZAAkgGQAJIBkACcAZAAJAGQAJIBkAAkAZAATAGQAJwBkACSAZAAJAGQACQBkABMAZAATAGQAIgBkAB0AZAAfgGQAG8BkABgAZAAJAGQADgBkABMAZAAUQGQAFEBkAAkAZAAJAGQACQBkAAkAZAAnAGQACQAAP7kAZAAdAAAAAIAAAADAAAAFAADAAEAAAAUAAQAkgAAABAAEAADAAAALwA5AEAAWgBgAHoAfv//AAAAIAAwADoAQQBbAGEAe///AAAABgAA/8EAAP+7AAAAAQAQAAAALAAAADYAAAA+AAAAAQBEAEgARQBUAFoAXABJAFEAUgBAAFUAQwBTAEYASwBCAEoAWABWAFcARwBbAE8AQQBQAF4ATABgAE0AXQBOAFkAAAAAAAAAAACHAQsBewIGAloCrQMyA8IEFgR3BREFYgY2BuAHcQfcCIUJFQmFCdgKaAr4C84McgzrDUcNoQ4yDo4PIA9xD8oQURDaEScRiRILEl4TChN/E+kUbRTwFUkVjRXjFlkWwhddF9EYXBijGTQZiBnvGmAa2RtXG9UcMRy4HTUdrB4gHlUeiR7SH08fbR/KH/8gHSBpIN4g8yFfIcwiMiKYIwojeyOQJEYkhySoJQUlYSXIJoonOyf0KFgoqCjIKNEAAgAkAAABbAIwAFMAZwAAJAcWFRQHIyY1NDcmNTQ3IxYVFAcWFRQHIyY1NDcmNTQ3MyY1NDcmNTQ3MyY1NDczJjU0NzMmNTQ3MxYVFAczFhUUBzMWFRQHMxYVFAcWFRQHMxYVJjU0NyMmNTQ3IxYVFAcjFhUUBzMBbAQEBFAEBAQEoAQEBARQBAQEBB4EBAQEFAQEHgQEFAQEeAQEFAQEHgQEFAQEBAQeBHYEFAQEPAQEFAQEZGEREBgXEREXGBARFxgQEBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGIkXGBARFxgQEBgXERAYFxEAAwAkAAABbAIwAD0ATwBhAAAAByMWFRQHMxYVFAcWFRQHIxYVFAchJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyEWFRQHMxYVFAcWFQY1NDcmNTQ3IxYVFAcWFRQHMwY1NDcjFhUUBxYVFAczJjU0NwFsBCgEBCgEBAQEKAQE/ugEBAQEBAQEBAQEBAQEBAEYBAQoBAQEWAQEBKAEBAQEoAQEoAQEBASgBAQBUREQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXFxgQERcYEBAYFxEQGBcRjxcYEBAYFxEQGBcRERcYEAAAAQAkAAABbAIwAFUAACUWFRQHIxYVFAcjJjU0NyMmNTQ3IyY1NDcmNTQ3JjU0NzMmNTQ3MyY1NDczFhUUBzMWFRQHIyY1NDcjFhUUByMWFRQHFhUUBxYVFAczFhUUBzMmNTQ3AWgEBCgEBMgEBCgEBCgEBAQEBAQoBAQoBATIBAQoBARQBAR4BAQoBAQEBAQEKAQEeAQEoBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcRERcYEBAYFxEQGBcREBgXERAYFxEQGBcRERcYEAACACQAAAFsAjAAPQBpAAAAFRQHFhUUByMWFRQHIxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHMxYVFAczFhUUBwY1NDcmNTQ3JjU0NyMmNTQ3IxYVFAcWFRQHFhUUBxYVFAcWFRQHMyY1NDczAWwEBAQoBAQoBATwBAQEBAQEBAQEBAQEBATwBAQoBAQoBARUBAQEBAQoBAR4BAQEBAQEBAQEBHgEBCgBMBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxGPFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxERFxgQAAEATAAAAUQCMAA9AAA3FhUUBxYVFAczFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcjFhUUBxYVFAczFhUUB6AEBAQEoAQE8AQEBAQEBAQEBAQEBAQE8AQEoAQEBASgBATwEBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEAAAEATAAAAUQCMAA8AAAAFRQHIxYVFAcWFRQHFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcjFhUUBxYVFAczAUQEoAQEBAQEBFAEBAQEBAQEBAQEBAQEBPAEBKAEBAQEoAEwGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEQABACQAAAFsAjAAZgAAABUUBxYVFAcWFRQHIxYVFAcjJjU0NyMmNTQ3IyY1NDcmNTQ3JjU0NzMmNTQ3MyY1NDczFhUUBzMWFRQHIyY1NDcjFhUUByMWFRQHFhUUBxYVFAczFhUUBzMmNTQ3JjU0NyMmNTQ3MwFsBAQEBAQoBATIBAQoBAQoBAQEBAQEKAQEKAQEyAQEKAQEUAQEeAQEKAQEBAQEBCgEBHgEBAQEPAQEjAEwGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcRERcYEBAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQAAEAJAAAAWwCMABtAAAAFRQHFhUUBxYVFAcWFRQHFhUUBxYVFAcjJjU0NyY1NDcmNTQ3IxYVFAcWFRQHFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcWFRQHFhUUBzMmNTQ3JjU0NyY1NDczFhUUBwFsBAQEBAQEBAQEBARQBAQEBAQEoAQEBAQEBFAEBAQEBAQEBAQEBAQEBFAEBAQEBASgBAQEBAQEUAQEAdAYFxEQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxERFxgQERcYEBEXGBAQGBcRAAEAYAAAATACMAA9AAAlFhUUByMmNTQ3MyY1NDcmNTQ3JjU0NyY1NDcmNTQ3IyY1NDczFhUUByMWFRQHFhUUBxYVFAcWFRQHFhUUBwEsBATIBAQ8BAQEBAQEBAQEBDwEBMgEBDwEBAQEBAQEBAQEUBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcRAAEAJAAAAVgCMABHAAAAByMWFRQHFhUUBxYVFAcWFRQHFhUUByMWFRQHIyY1NDcjJjU0NzMWFRQHMyY1NDcmNTQ3JjU0NyY1NDcmNTQ3IyY1NDczFhUBWAQ8BAQEBAQEBAQEBCgEBKAEBCgEBFAEBFAEBAQEBAQEBAQEPAQEyAQB8REQGBcREBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGAAAAQAkAAABbAIwAHcAACUWFRQHIyY1NDcjJjU0NyMmNTQ3IxYVFAcWFRQHFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcWFRQHFhUUBzMmNTQ3MyY1NDczJjU0NzMWFRQHIxYVFAcjFhUUByMWFRQHMxYVFAczFhUUBwFoBARQBAQeBAQ8BARGBAQEBAQEUAQEBAQEBAQEBAQEBAQEUAQEBAQEBEYEBDwEBB4EBFAEBB4EBDwEBDIEBDIEBDwEBFAQGBcRERcYEBEXGBARFxgQEBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEREXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcREBgXEQABAEwAAAFsAjAAOgAAJBUUByEmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcWFRQHFhUUBxYVFAcWFRQHFhUUBzMBbAT+6AQEBAQEBAQEBAQEBAQEUAQEBAQEBAQEBAQEBMhAGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcREBgXEQABACQAAAFsAjAApQAAABUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3IxYVFAcWFRQHIxYVFAcWFRQHIyY1NDcmNTQ3IyY1NDcmNTQ3IxYVFAcWFRQHFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDczFhUUBzMWFRQHMxYVFAczJjU0NzMmNTQ3MyY1NDczFhUUBwFsBAQEBAQEBAQEBARQBAQEBAQEBAQEBB4EBAQEFAQEBAQ8BAQEBBQEBAQEHgQEBAQEBAQEBARQBAQEBAQEBAQEBAQEBARkBAQeBAQPBAQeBAQPBAQeBARkBAQB0BgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEREXGBARFxgQERcYEBAYFxEAAQAkAAABbAIwAIMAAAAVFAcWFRQHFhUUBxYVFAcWFRQHFhUUByMmNTQ3IyY1NDcjJjU0NyMmNTQ3IxYVFAcWFRQHFhUUBxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHMxYVFAczFhUUBzMWFRQHMyY1NDcmNTQ3JjU0NyY1NDczFhUUBwFsBAQEBAQEBAQEBARQBAQyBAQeBAQoBAQoBAQEBAQEBARQBAQEBAQEBAQEBAQEBARkBAQeBAQeBAQoBAQoBAQEBAQEBARQBAQB0BgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBAQGBcRAAIAJAAAAWwCMABBAG8AAAAVFAcWFRQHIxYVFAcjFhUUByMmNTQ3IyY1NDcjJjU0NyY1NDcmNTQ3MyY1NDczJjU0NzMWFRQHMxYVFAczFhUUBwY1NDcmNTQ3JjU0NyMmNTQ3IxYVFAcjFhUUBxYVFAcWFRQHMxYVFAczJjU0NzMBbAQEBB4EBDIEBKAEBDIEBB4EBAQEBAQeBAQyBASgBAQyBAQeBARUBAQEBAQeBARkBAQeBAQEBAQEHgQEZAQEHgEwGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEY8XGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXEREXGBAAAgAkAAABbAIwADwATgAAAAcWFRQHIxYVFAcjFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDchFhUUBzMWFQY1NDcmNTQ3IxYVFAcWFRQHMwFsBAQEKAQEyAQEBAQEBFAEBAQEBAQEBAQEBAQEBAEYBAQoBFgEBASgBAQEBKABoREQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBhnFxgQERcYEBAYFxEQGBcRAAIAJP9gAWwCMABVAIMAAAAVFAcWFRQHIxYVFAcjFhUUBzMWFRQHMxYVFAcjJjU0NyMmNTQ3IyY1NDcjJjU0NyMmNTQ3JjU0NyY1NDczJjU0NzMmNTQ3MxYVFAczFhUUBzMWFRQHBjU0NyY1NDcmNTQ3IyY1NDcjFhUUByMWFRQHFhUUBxYVFAczFhUUBzMmNTQ3MwFsBAQEHgQEMgQEKAQEKAQEUAQEKAQEeAQEMgQEHgQEBAQEBB4EBDIEBKAEBDIEBB4EBFQEBAQEBB4EBGQEBB4EBAQEBAQeBARkBAQeATAYFxEQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEY8XGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXEREXGBAAAgAkAAABbAIwAFsAbQAAJRYVFAcjJjU0NyMmNTQ3IyY1NDcjFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDchFhUUBzMWFRQHIxYVFAcjFhUUBzMWFRQHMxYVFAcCNTQ3JjU0NyMWFRQHFhUUBzMBaAQEUAQEHgQEHgQEZAQEBAQEBFAEBAQEBAQEBAQEBAQEBAEYBAQoBAQUBAQ8BAQUBAQeBARKBAQEjAQEBASMUBAYFxERFxgQERcYEBEXGBAQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcRAQEXGBARFxgQEBgXERAYFxEAAQAkAAABbAIwAFUAACQVFAcWFRQHIxYVFAcjJjU0NyMmNTQ3MxYVFAczJjU0NyY1NDcjJjU0NyMmNTQ3JjU0NzMmNTQ3MxYVFAczFhUUByMmNTQ3IxYVFAcWFRQHMxYVFAczAWwEBAQoBATwBAQoBARQBASgBAQEBMgEBCgEBAQEKAQE8AQEKAQEUAQEoAQEBATIBAQo4BgXERAYFxEQGBcRERcYEBEXGBAQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxERFxgQEBgXERAYFxEQGBcRAAABACQAAAFsAjAAOwAAAAcjFhUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyMmNTQ3IRYVAWwEeAQEBAQEBAQEBAQEBFAEBAQEBAQEBAQEBAR4BAQBQAQB8REQGBcREBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgAAQAkAAABbAIwAG0AAAAVFAcWFRQHFhUUBxYVFAcWFRQHIxYVFAcjJjU0NyMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDczFhUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHMyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHAWwEBAQEBAQEBAQoBATwBAQoBAQEBAQEBAQEBAQEUAQEBAQEBAQEBAQEBKAEBAQEBAQEBAQEBARQBAQB0BgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEAAQAkAAABbAIwAG8AAAAVFAcWFRQHIxYVFAcjFhUUByMWFRQHIxYVFAcjJjU0NyMmNTQ3IyY1NDcjJjU0NyMmNTQ3JjU0NyY1NDczFhUUBxYVFAcWFRQHMxYVFAczFhUUBzMmNTQ3MyY1NDczJjU0NyY1NDcmNTQ3MxYVFAcBbAQEBB4EBB4EBBQEBCgEBFAEBCgEBBQEBB4EBB4EBAQEBARQBAQEBAQEHgQEHgQEKAQEHgQEHgQEBAQEBFAEBAHQGBcREBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEAAQAkAAABbAIwAKcAAAAVFAcWFRQHFhUUByMWFRQHFhUUByMWFRQHIyY1NDcjJjU0NyMWFRQHIxYVFAcjJjU0NyMmNTQ3JjU0NyMmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcWFRQHFhUUBxYVFAcWFRQHMyY1NDczJjU0NyY1NDcmNTQ3JjU0NzMWFRQHFhUUBxYVFAcWFRQHMxYVFAczJjU0NyY1NDcmNTQ3JjU0NyY1NDczFhUUBwFsBAQEBAQeBAQEBBQEBDwEBBQEBDwEBBQEBDwEBBQEBAQEHgQEBAQEBAQEUAQEBAQEBAQEBAQeBAQUBAQEBAQEBAQ8BAQEBAQEBAQUBAQeBAQEBAQEBAQEBFAEBAHQGBcREBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXEQABACQAAAFsAjAAgQAAJRYVFAcjJjU0NyMmNTQ3IyY1NDcjFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDczJjU0NyMmNTQ3IyY1NDcjJjU0NzMWFRQHMxYVFAczFhUUBzMmNTQ3MyY1NDczJjU0NzMWFRQHIxYVFAcjFhUUByMWFRQHMxYVFAczFhUUBwFoBARQBAQeBAQUBAQ8BAQUBAQeBARQBAQeBAQoBAQeBAQeBAQoBAQeBARQBAQeBAQUBAQ8BAQUBAQeBARQBAQeBAQoBAQeBAQeBAQoBARQEBgXEREXGBARFxgQERcYEBAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxERFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXERAYFxEAAQAkAAABbAIwAFsAAAAHFhUUByMWFRQHIxYVFAcjFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyMmNTQ3IyY1NDcjJjU0NyY1NDczFhUUBxYVFAczFhUUBzMmNTQ3MyY1NDcmNTQ3MxYVAWwEBAQoBAQoBAQoBAQEBAQEUAQEBAQEBCgEBCgEBCgEBAQEUAQEBAQoBARQBAQoBAQEBFAEAfEREBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEREXGBARFxgQERcYEBAYAAABADgAAAFYAjAAQwAAAAcjFhUUByMWFRQHIxYVFAcjFhUUBzMWFRQHISY1NDcmNTQ3MyY1NDczJjU0NzMmNTQ3MyY1NDcjJjU0NyEWFRQHFhUBWAQeBAQ8BAQ8BAQyBATIBAT+6AQEBAQyBAQ8BAQ8BAQeBATIBAQBGAQEBAGhERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGAAAAQAkAAABbAGQAEMAACQVFAcjJjU0NyMmNTQ3IxYVFAczFhUUByMmNTQ3IyY1NDczJjU0NzMmNTQ3IyY1NDczFhUUBzMWFRQHFhUUBxYVFAczAWwEUAQEKAQEeAQEeAQEoAQEKAQEKAQEoAQEjAQEtAQEKAQEBAQEBChAGBcRERcYEBEXGBAQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXEQAAAwAkAAABbAIwADwAZABuAAA2FRQHIxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHFhUUBxYVFAczFhUUByMWFRQHNgcjFhUUByMmNTQ3MyY1NDcjJjU0NyMmNTQ3MxYVFAczFhUUBzMWFQY3MxYVFAcjJjV8BCgEBCgEBAQEBAQEBAQEBAQEBFAEBAQEBAQoBAQoBAT0BCgEBFAEBCgEBCgEBFAEBHgEBCgEBCgE+AR4BAR4BJAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcREREQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBiIEBAYFxERFwABACQAAAFsAZAARQAAJRYVFAcjFhUUByMmNTQ3IyY1NDcjJjU0NzMmNTQ3MyY1NDczFhUUBzMWFRQHIyY1NDcjFhUUByMWFRQHMxYVFAczJjU0NwFoBAQoBATIBAQoBAQoBAQoBAQoBATIBAQoBARQBAR4BAQoBAQoBAR4BASgEBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcRERcYEBAYFxEQGBcREBgXEREXGBAAAgAkAAABbAIwAD0AbwAAABUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHIyY1NDcjJjU0NzMmNTQ3IyY1NDczJjU0NyY1NDcmNTQ3MxYVFAcGByMWFRQHIxYVFAczFhUUBzMWFRQHIyY1NDcjJjU0NyMmNTQ3MyY1NDczJjU0NzMWFQFsBAQEBAQEBAQEBARQBAQeBAQeBAQeBAQeBAQEBAQEUAQEfgRkBAQeBAQeBARkBARuBAQyBAQeBAQeBAQyBARuBAHQGBcREBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXEY8REBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgAAAIAJAAAAWwBkAAwADoAAAAHFhUUByMWFRQHMxYVFAcjJjU0NyMmNTQ3IyY1NDczJjU0NzMmNTQ3MxYVFAczFhUGNTQ3IxYVFAczAWwEBATSBASqBATIBAQyBAQeBAQeBAQyBATIBAQoBFgEggQEggEBERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxcYEBAYFxEAAAEATAAAAUQCMABBAAABFhUUByMWFRQHFhUUBxYVFAczFhUUByMmNTQ3MyY1NDcmNTQ3JjU0NyMmNTQ3MyY1NDczJjU0NzMWFRQHIxYVFAcBQAQEeAQEBAQEBFAEBMgEBCgEBAQEBAQoBAQoBAQoBASgBAR4BAQBkBAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcRAAABACT/YAFsAZAAaAAAABUUBxYVFAcWFRQHFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDcjJjU0NzMmNTQ3JjU0NyMWFRQHIxYVFAczFhUUBzMWFRQHIyY1NDcjJjU0NyMmNTQ3MyY1NDczJjU0NzMWFRQHAWwEBAQEBAQEKAQEKAQEoAQEeAQEKAQEKAQEKAQEBASCBAQeBAQeBARaBAR4BAQyBAQeBAQeBAQyBATwBAQBMBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXEQACACQAAAFsAjAAOwBnAAASBzMWFRQHIxYVFAcWFRQHFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcWFRQHFhUWFRQHFhUUBxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyMmNTQ3MxYVFAczFhUUB3wEHgQEHgQEBAQEBFAEBAQEBAQEBAQEBAQEBFAEBAQEBPAEBAQEBFAEBAQEBAQEBIIEBKAEBDIEBAFRERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGIgYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEAAgBMAAABRAIwAAkANgAAEyY1NDczFhUUBxIVFAcjJjU0NzMmNTQ3JjU0NyY1NDcjJjU0NzMWFRQHFhUUBxYVFAcWFRQHM6AEBFAEBFQE8AQEUAQEBAQEBDwEBIwEBAQEBAQEBFAB4BEXGBAQGBcR/mAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEAAAIATP9gARwCMAAJAEgAABMmNTQ3MxYVFAcWFRQHFhUUBxYVFAcWFRQHFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDcmNTQ3JjU0NyY1NDcjJjU0NzPIBARQBAQEBAQEBAQEBAQEKAQEKAQEeAQEUAQEKAQEBAQEBAQEUAQEoAHgERcYEBAYFxFgGBcREBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEAABACQAAAFsAjAAYwAAJBUUByMmNTQ3IyY1NDcjFhUUBxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHFhUUBxYVFAcWFRQHMyY1NDczJjU0NzMWFRQHIxYVFAcjFhUUBzMWFRQHMwFsBIwEBCgEBDwEBAQEUAQEBAQEBAQEBAQEBAQEUAQEBAQEBAQEPAQEKAQEeAQEUAQEKAQEKAQEZEAYFxERFxgQERcYEBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxERFxgQERcYEBAYFxEQGBcREBgXERAYFxEAAAEATAAAAUQCMAA8AAAkFRQHIyY1NDczJjU0NyY1NDcmNTQ3JjU0NyY1NDcjJjU0NzMWFRQHFhUUBxYVFAcWFRQHFhUUBxYVFAczAUQE8AQEUAQEBAQEBAQEBAQ8BASMBAQEBAQEBAQEBAQEUEAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcRAAADACQAAAFsAZAAKgBWAIIAABIHMxYVFAcWFRQHFhUUBxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDczFhUWBzMWFRQHFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcjJjU0NzMWFRYVFAcWFRQHFhUUByMmNTQ3JjU0NyY1NDcmNTQ3IyY1NDczFhUUBzMWFRQHXgQeBAQEBAQEBARQBAQEBAQEBAQEBDIEbgQeBAQEBAQEBAQ8BAQEBAQEBAQyBARQBKAEBAQEBFAEBAQEBAQEBDIEBFoEBCgEBAFRERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGIgYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEAAAIAJAAAAWwBkAArAFcAABIHMxYVFAcjFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFhUUBxYVFAcWFRQHIyY1NDcmNTQ3JjU0NyY1NDcjJjU0NzMWFRQHMxYVFAdyBCgEBB4EBAQEBARQBAQEBAQEBAQEBEYE+gQEBAQEUAQEBAQEBAQEggQEoAQEMgQEAVEREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBiIGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcRAAIAJAAAAWwBkAAxAE8AACQHIxYVFAcjFhUUByMmNTQ3IyY1NDcjJjU0NzMmNTQ3MyY1NDczFhUUBzMWFRQHMxYVByY1NDcjJjU0NyMWFRQHIxYVFAczFhUUBzMmNTQ3AWwEHgQEMgQEoAQEMgQEHgQEHgQEMgQEoAQEMgQEHgRUBAQeBARkBAQeBAQeBARkBASxERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYKBEXGBARFxgQEBgXERAYFxEQGBcRERcYEAAAAQAk/2ABbAGQAGUAACQHIxYVFAcjFhUUByMWFRQHFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAczFhUUByMWFRQHFhUUBzMmNTQ3MyY1NDcjJjU0NyMmNTQ3MxYVFAczFhUUBzMWFQFsBCgEBCgEBKAEBAQEUAQEBAQEBAQEBAQEBAQEUAQEKAQEKAQEBAR4BAQoBAQoBARQBAR4BAQoBAQoBLEREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgAAQAk/2ABbAGQAGQAAAAVFAcWFRQHFhUUBxYVFAcWFRQHFhUUByMmNTQ3JjU0NyY1NDcjJjU0NzMmNTQ3JjU0NyMWFRQHIxYVFAczFhUUBzMWFRQHIyY1NDcjJjU0NyMmNTQ3MyY1NDczJjU0NzMWFRQHAWwEBAQEBAQEBAQEBFAEBAQEBAQoBAQoBAQEBHgEBCgEBCgEBFAEBHgEBCgEBCgEBCgEBCgEBPAEBAEwGBcREBgXERAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcRAAEAJAAAAWwBkABCAAAAFRQHIyY1NDcjFhUUByMWFRQHFhUUBzMWFRQHIyY1NDczJjU0NyY1NDcmNTQ3IyY1NDczFhUUBzMmNTQ3MxYVFAczAWwEUAQERgQEHgQEBAQ8BATIBAQ8BAQEBAQEPAQEZAQEKAQElgQEHgEwGBcRERcYEBAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxERFxgQEBgXEQABADgAAAFYAZAAMQAAJAcjFhUUByMmNTQ3MyY1NDcjJjU0NyMmNTQ3MyY1NDczFhUUByMWFRQHMxYVFAczFhUBWAQoBATcBAS0BASgBAQoBAQoBATcBAS0BASgBAQoBGEREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgAAQAkAAABRAIwAD8AACUWFRQHIyY1NDcjJjU0NyY1NDcmNTQ3IyY1NDczJjU0NyY1NDczFhUUBxYVFAczFhUUByMWFRQHFhUUBxYVFAcBQAQEoAQEKAQEBAQEBFAEBFAEBAQEUAQEBAR4BAR4BAQEBAQEUBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcRAAIAJAAAAWwBkAAsAFgAADYHMxYVFAcjJjU0NyMmNTQ3JjU0NyY1NDcmNTQ3MxYVFAcWFRQHFhUUBzMWFTYVFAcWFRQHFhUUBxYVFAcjJjU0NyMmNTQ3MyY1NDcmNTQ3JjU0NzMWFRQHmgRkBASgBAQyBAQEBAQEBARQBAQEBAQEHgTSBAQEBAQEBFAEBB4EBB4EBAQEBARQBARhERAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYuBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXEQAAAQAkAAABbAGQAE8AAAAHIxYVFAcjFhUUByMWFRQHIxYVFAcjJjU0NyMmNTQ3IyY1NDcjJjU0NyMmNTQ3MxYVFAczFhUUBzMWFRQHMyY1NDczJjU0NzMmNTQ3MxYVAWwEHgQEHgQEFAQEKAQEUAQEKAQEFAQEHgQEHgQEUAQEHgQEHgQEKAQEHgQEHgQEUAQBUREQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxERFxgQERcYEBEXGBAQGAAAAQAkAAABbAGQAHcAAAAHFhUUByMWFRQHFhUUByMWFRQHIyY1NDcjJjU0NyMWFRQHIxYVFAcjJjU0NyMmNTQ3JjU0NyMmNTQ3JjU0NzMWFRQHFhUUBxYVFAczJjU0NzMmNTQ3JjU0NzMWFRQHFhUUBzMWFRQHMyY1NDcmNTQ3JjU0NzMWFQFsBAQEHgQEBAQUBAQ8BAQUBAQ8BAQUBAQ8BAQUBAQEBB4EBAQEUAQEBAQEBB4EBBQEBAQEPAQEBAQUBAQeBAQEBAQEUAQBUREQGBcREBgXERAYFxEQGBcRERcYEBEXGBAQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcRERcYEBEXGBARFxgQEBgXERAYFxEQGBcRERcYEBEXGBARFxgQEBgAAAEAOAAAAVgBkABZAAAlFhUUByMmNTQ3IyY1NDcjFhUUByMWFRQHIyY1NDczJjU0NzMmNTQ3IyY1NDcjJjU0NzMWFRQHMxYVFAczJjU0NzMmNTQ3MxYVFAcjFhUUByMWFRQHMxYVFAcBVAQEUAQEHgQEMgQEKAQEUAQEKAQEKAQEKAQEKAQEUAQEKAQEMgQEHgQEUAQEHgQEMgQEMgQEUBAYFxERFxgQERcYEBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXEREXGBARFxgQEBgXERAYFxEQGBcREBgXEQABABr/YAFsAZAAawAAAAcjFhUUByMWFRQHIxYVFAcjFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3JjU0NyMmNTQ3IyY1NDcjJjU0NyMmNTQ3MxYVFAczFhUUBzMWFRQHFhUUBzMmNTQ3MyY1NDczJjU0NzMmNTQ3MxYVAWwEHgQEHgQEFAQEHgQEFAQEKAQEeAQEUAQEBAQoBAQUBAQeBAQeBARQBAQeBAQeBAQEBB4EBBQEBB4EBB4EBFAEAVEREBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQEBgAAAMAOAAAAVgBkAATAB0AMAAAAAcjJjU0NyMmNTQ3IRYVFAcjFhUGByMmNTQ3MxYVFhUUByEmNTQ3JjU0NzMWFRQHMwEwBFAEBKAEBAEYBAQoBFAEUAQEUAR4BP7oBAQEBFAEBMgBARERFxgQERcYEBAYFxEQGGcRERcYEBAYiBgXEREXGBARFxgQEBgXEQAEAEIAAAFOAjAACQA1AGEAawAAEgcjJjU0NzMWFQIVFAcjJjU0NyMmNTQ3JjU0NyY1NDczJjU0NzMWFRQHFhUUBxYVFAcWFRQHNhUUBxYVFAcjFhUUByMmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHMxYVFAcCNzMWFRQHIyY1/gRkBARkBGQEMgQEHgQEBAQEBB4EBDIEBAQEBAQEBLgEBAQeBAQyBAQEBAQEBAQEBDIEBB4EBLgEZAQEZAQB8RERFxgQEBj+iBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXEZAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxH/ABAQGBcRERcAAAEATAAAAUQCMAA9AAAkFRQHIyY1NDczJjU0NyY1NDcmNTQ3JjU0NyMmNTQ3MyY1NDczFhUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHMwFEBPAEBFAEBAQEBAQEBDwEBDwEBFAEBAQEBAQEBAQEBARQQBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXERAYFxEAAAEAOAAAAVgCMABNAAAAByMWFRQHIxYVFAcjFhUUBzMWFRQHISY1NDczJjU0NzMmNTQ3MyY1NDczJjU0NyY1NDcjFhUUByMmNTQ3MyY1NDczFhUUBzMWFRQHFhUBWAQyBAQyBAQyBASWBAT+6AQEMgQEMgQEMgQEMgQEBASMBAQ8BAQoBATIBAQoBAQEAVEREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxERFxgQERcYEBAYFxEQGBcREBgAAQA4AAABWAIwAFUAAAAHIxYVFAczFhUUBxYVFAcjFhUUByMmNTQ3IyY1NDczFhUUBzMmNTQ3JjU0NyMmNTQ3MyY1NDcmNTQ3IxYVFAcjJjU0NzMmNTQ3MxYVFAczFhUUBxYVAVgEKAQEKAQEBAQoBATIBAQoBARQBAR4BAQEBGQEBGQEBAQEeAQEUAQEKAQEyAQEKAQEBAFRERAYFxEQGBcREBgXERAYFxERFxgQERcYEBAYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxERFxgQERcYEBAYFxEQGBcREBgAAAEAJAAAAWwCMABcAAAkByMWFRQHFhUUByMmNTQ3JjU0NyMmNTQ3MyY1NDczJjU0NzMmNTQ3MxYVFAcjFhUUByMWFRQHMyY1NDcmNTQ3JjU0NyMmNTQ3MxYVFAcWFRQHFhUUBxYVFAczFhUBbAQoBAQEBFAEBAQEyAQEHgQEHgQEHgQEMgQEHgQEHgQEeAQEBAQEBDwEBIwEBAQEBAQEBCgEsREQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgAAgA4AAABbAIwACMAXwAAEgczFhUUByMmNTQ3JjU0NyY1NDcmNTQ3IRYVFAcjFhUUBxYVFgcjFhUUByMWFRQHIyY1NDcjJjU0NzMWFRQHMyY1NDczJjU0NyMmNTQ3IyY1NDczFhUUBzMWFRQHMxYVkAQeBARuBAQEBAQEBAQBDgQEvgQEBNwEHgQEMgQEtAQEKAQEPAQEggQEHgQEHgQEUAQEbgQEMgQEHgQBUREQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBi3ERAYFxEQGBcRERcYEBEXGBAQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgAAwAzAAABXQIwAAkANwBdAAAAByMmNTQ3MxYVAhUUByMmNTQ3IyY1NDcmNTQ3JjU0NzMmNTQ3MxYVFAcjFhUUBxYVFAczFhUUBzYHFhUUByMWFRQHIyY1NDczJjU0NyY1NDcjJjU0NzMWFRQHMxYVATUEjAQEjASMBFAEBB4EBAQEBAQeBARQBAQeBAQEBB4EBLgEBAQ8BAR4BARkBAQEBGQEBIwEBCgEAfERERcYEBAY/ogYFxERFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxERERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGAAAAQA4AAABWAIwAEQAAAAHFhUUByMWFRQHIxYVFAcjFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDczJjU0NzMmNTQ3MyY1NDcjJjU0NyEWFQFYBAQEHgQEHgQEHgQEHgQEHgQEUAQEHgQEHgQEHgQEHgQEHgQEyAQEARgEAfEREBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYAAMAQgAAAU4CMABBAFMAZQAAAAcjFhUUBzMWFRQHFhUUByMWFRQHIyY1NDcjJjU0NyY1NDczJjU0NyMmNTQ3JjU0NzMmNTQ3MxYVFAczFhUUBxYVBjU0NyY1NDcjFhUUBxYVFAczBjU0NyMWFRQHFhUUBzMmNTQ3AU4EMgQEMgQEBAQyBASgBAQyBAQEBDIEBDIEBAQEMgQEoAQEMgQEBFgEBARkBAQEBGQEBGQEBAQEZAQEAVEREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxcYEBEXGBAQGBcREBgXEY8XGBAQGBcREBgXEREXGBAAAAMAMwAAAV0CMAAlAFMAXQAAEgczFhUUByMmNTQ3IyY1NDcmNTQ3MyY1NDczFhUUByMWFRQHFhUWFRQHFhUUByMWFRQHIyY1NDczJjU0NyY1NDcjJjU0NyY1NDczFhUUBzMWFRQHAjczFhUUByMmNYsEZAQEjAQEKAQEBAQ8BAR4BARkBAQE0gQEBB4EBFAEBB4EBAQEHgQEBARQBAQeBAT+BIwEBIwEAVEREBgXEREXGBARFxgQERcYEBEXGBAQGBcREBgXERAYOBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXEf8AEBAYFxERFwAFADgAUAFYAeAALQA3AEEASwBVAAAAFRQHIxYVFAcWFRQHIyY1NDcmNTQ3IyY1NDczJjU0NyY1NDczFhUUBxYVFAczJhUUByMmNTQ3MxYHIyY1NDczFhUENzMWFRQHIyY1JRYVFAcjJjU0NwEIBB4EBAQEPAQEBAQeBAQeBAQEBDwEBAQEHnQEUAQEUMwEUAQEUAT+4ARQBARQBAEcBARQBAQBMBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXEUAYFxERFxgQPxERFxgQEBiIEBAYFxERFygQGBcRERcYEAAAAQAk/7ABbAKAAFkAAAQVFAcjJjU0NyMmNTQ3IyY1NDcjJjU0NyMmNTQ3IyY1NDcjJjU0NyMmNTQ3IyY1NDczFhUUBzMWFRQHMxYVFAczFhUUBzMWFRQHMxYVFAczFhUUBzMWFRQHMwFsBFAEBB4EBB4EBB4EBB4EBB4EBB4EBB4EBB4EBFAEBB4EBB4EBB4EBB4EBB4EBB4EBB4EBB4QGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcREBgXERAYFxEAAAIAkgAAAP4B4AARACMAABIHFhUUByMmNTQ3JjU0NzMWFRAVFAcWFRQHIyY1NDcmNTQ3M/4EBARkBAQEBGQEBAQEZAQEBARkAaEREBgXEREXGBARFxgQEBj+2BgXERAYFxERFxgQERcYEAABAJL/YAD+AKAAJAAANhUUBxYVFAcjFhUUByMmNTQ3MyY1NDcjJjU0NyY1NDczFhUUB/4EBAQoBAQ8BAQoBAQoBAQEBGQEBEAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBAQGBcRAAIAnAAAAPQCMAApADMAABIVFAcWFRQHFhUUBxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDczFhUUBxEWFRQHIyY1NDf0BAQEBAQEBFAEBAQEBAQEBAQEUAQEBARQBAQB0BgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXEf5wEBgXEREXGBAAAgAkAFABbAIwAE0AXwAAJRYVFAcjFhUUByMmNTQ3IxYVFAcjJjU0NyMmNTQ3MyY1NDcmNTQ3IyY1NDczJjU0NzMWFRQHMyY1NDczFhUUBzMWFRQHIxYVFAcWFRQHJjU0NyY1NDcjFhUUBxYVFAczAWgEBDIEBFAEBDwEBFAEBDIEBDIEBAQEMgQEMgQEUAQEPAQEUAQEMgQEMgQEBARUBAQEPAQEBAQ88BAYFxEQGBcRERcYEBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcRERcYEBAYFxEQGBcREBgXERAYFxERFxgQERcYEBAYFxEQGBcRAAEAkgAAAP4AoAARAAA2BxYVFAcjJjU0NyY1NDczFhX+BAQEZAQEBARkBGEREBgXEREXGBARFxgQEBgAAAIAJAAAAVgCMAA5AEMAAAAHFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDcmNTQ3IxYVFAcjJjU0NzMmNTQ3MxYVFAczFhUDFhUUByMmNTQ3AVgEBAQyBAQyBARQBAQyBAQyBAQEBIwEBFAEBDwEBMgEBCgEaAQEUAQEAaEREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxERFxgQERcYEBAYFxEQGP6YEBgXEREXGBAAAAIATAHgAUQCgAARACMAABIVFAcWFRQHIyY1NDcmNTQ3MxYHFhUUByMmNTQ3JjU0NzMWFaQEBARQBAQEBFCkBAQEUAQEBARQBAJwGBcREBgXEREXGBARFxgQPxEQGBcRERcYEBEXGBAQGAABAJwB4AD0AoAAEQAAEgcWFRQHIyY1NDcmNTQ3MxYV9AQEBFAEBAQEUAQCQREQGBcRERcYEBEXGBAQGAACAJL/YAD+AeAAEQA2AAASBxYVFAcjJjU0NyY1NDczFhUQFRQHFhUUBxYVFAcjFhUUByMmNTQ3MyY1NDcjJjU0NyY1NDcz/gQEBGQEBAQEZAQEBAQEBCgEBDwEBCgEBCgEBAQEZAGhERAYFxERFxgQERcYEBAY/tgYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQAAEAJP+wAWwCgABZAAAAByMWFRQHIxYVFAcjFhUUByMWFRQHIxYVFAcjFhUUByMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDczJjU0NzMmNTQ3MyY1NDczJjU0NzMmNTQ3MyY1NDczFhUBbAQeBAQeBAQeBAQeBAQeBAQeBAQeBAQeBARQBAQeBAQeBAQeBAQeBAQeBAQeBAQeBAQeBARQBAJBERAYFxEQGBcREBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgAAAEAJAAAAWwAUAAJAAAkFRQHISY1NDchAWwE/sAEBAFAQBgXEREXGBAAAAEATP+wAUQCgABRAAAhFhUUByMmNTQ3IyY1NDcmNTQ3JjU0NyMmNTQ3MyY1NDcmNTQ3JjU0NzMmNTQ3MxYVFAcjFhUUBxYVFAcWFRQHIxYVFAczFhUUBxYVFAcWFRQHAUAEBHgEBCgEBAQEBARQBARQBAQEBAQEKAQEeAQEUAQEBAQEBCgEBCgEBAQEBAQQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcREBgXERAYFxEAAAEATP+wAUQCgABRAAAAByMWFRQHFhUUBxYVFAcjFhUUByMmNTQ3MyY1NDcmNTQ3JjU0NzMmNTQ3IyY1NDcmNTQ3JjU0NyMmNTQ3MxYVFAczFhUUBxYVFAcWFRQHMxYVAUQEUAQEBAQEBCgEBHgEBFAEBAQEBAQoBAQoBAQEBAQEUAQEeAQEKAQEBAQEBFAEAQEREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGAAAAQCI/7ABHAKAAEsAACEWFRQHIyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NzMWFRQHIxYVFAcWFRQHFhUUBxYVFAcWFRQHFhUUBxYVFAcBGAQEjAQEBAQEBAQEBAQEBAQEBAQEBIwEBDwEBAQEBAQEBAQEBAQEBBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXERAYFxEQGBcREBgXEQAAAQB0/7ABCAKAAEsAAAAVFAcWFRQHFhUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHIyY1NDczJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyMmNTQ3MxYVFAcBCAQEBAQEBAQEBAQEBAQEBIwEBDwEBAQEBAQEBAQEBAQEBDwEBIwEBAIgGBcREBgXERAYFxEQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEAAwB+/7ABIQKAAAkASQBTAAAAByMmNTQ3MxYVAhUUByMmNTQ3IyY1NDcjJjU0NyY1NDcmNTQ3MyY1NDczJjU0NzMWFRQHIxYVFAcWFRQHFhUUBxYVFAcWFRQHMxcWFRQHIyY1NDcBIQQyBAQyBDIEMgQEGQQEHgQEBAQEBB4EBBkEBDIEBBkEBAQEBAQEBAQEGTIEBDIEBAJBEREXGBAQGP3oGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXERAYFxEQGBcREBgXEVAQGBcRERcYEAAAAwBv/7ABEgKAAAkASQBTAAASFRQHIyY1NDczEhUUBxYVFAcjFhUUByMWFRQHIyY1NDczJjU0NyY1NDcmNTQ3JjU0NyY1NDcjJjU0NzMWFRQHMxYVFAczFhUUBwI3MxYVFAcjJjWpBDIEBDJtBAQEHgQEGQQEMgQEGQQEBAQEBAQEBAQZBAQyBAQZBAQeBASfBDIEBDIEAnAYFxERFxgQ/rAYFxEQGBcREBgXERAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcR/rAQEBgXEREXAAEAYADwATABQAAJAAABFhUUByMmNTQ3ASwEBMgEBAFAEBgXEREXGBAAAAMAJP+wAWwCgABpAHsAjQAAJBUUBxYVFAcjFhUUByMWFRQHIyY1NDcjJjU0NyMmNTQ3MxYVFAczJjU0NyY1NDcjJjU0NyMmNTQ3JjU0NzMmNTQ3MyY1NDczFhUUBzMWFRQHMxYVFAcjJjU0NyMWFRQHFhUUBzMWFRQHMycmNTQ3JjU0NyMWFRQHFhUUBxY1NDcmNTQ3IxYVFAcWFRQHMwFsBAQEKAQEWgQEPAQEWgQEKAQEUAQEMgQEBARaBAQoBAQEBCgEBFoEBDwEBFoEBCgEBFAEBDIEBAQEWgQEKL4EBAQEMgQEBAScBAQEMgQEBAQy4BgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcRERcYEBAYFxEQGBcREBgXEVARFxgQERcYEBAYFxEQGBcR3xcYEBEXGBAQGBcREBgXEQABADgAUAFYAeAALQAAAAcjFhUUBxYVFAcjJjU0NyY1NDcjJjU0NzMmNTQ3JjU0NzMWFRQHFhUUBzMWFQFYBGQEBAQEUAQEBARkBARkBAQEBFAEBAQEZAQBAREQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGAAAAgBMAKABRAGQAAkAEwAAEjU0NzMWFRQHIxYVFAcjJjU0NzNMBPAEBPD0BPAEBPABURcYEBAYFxFgGBcRERcYEAAAAQBRAAABPwIwAEUAAAAHIxYVFAcjFhUUByMWFRQHIyY1NDczJjU0NzMmNTQ3MyY1NDcjJjU0NyMmNTQ3IyY1NDczFhUUBzMWFRQHMxYVFAczFhUBPwQyBAQyBAQyBARQBAQyBAQyBAQyBAQyBAQyBAQyBARQBAQyBAQyBAQyBAEBERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGAAAAQBRAAABPwIwAEUAACUWFRQHIyY1NDcjJjU0NyMmNTQ3IyY1NDczJjU0NzMmNTQ3MyY1NDczFhUUByMWFRQHIxYVFAcjFhUUBzMWFRQHMxYVFAcBOwQEUAQEMgQEMgQEMgQEMgQEMgQEMgQEUAQEMgQEMgQEMgQEMgQEMgQEUBAYFxERFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQEBgXERAYFxEQGBcREBgXERAYFxEQGBcRAAEAJACgAWwB4ABNAAAABxYVFAcjFhUUByMWFRQHIyY1NDcjJjU0NyMWFRQHIxYVFAcjJjU0NyY1NDczJjU0NzMmNTQ3MxYVFAczFhUUBzMmNTQ3MyY1NDczFhUBbAQEBB4EBB4EBGQEBB4EBDIEBBQEBDwEBAQEHgQEHgQEZAQEHgQEMgQEFAQEPAQBoREQGBcREBgXERAYFxERFxgQERcYEBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcRERcYEBEXGBAQGAAABQAkAAABbAIwAEUAYwBtAIsAlQAANxYVFAcjFhUUByMWFRQHIyY1NDczJjU0NzMmNTQ3MyY1NDczJjU0NzMmNTQ3MyY1NDczFhUUByMWFRQHIxYVFAcjFhUUBycmNTQ3MyY1NDczFhUUBzMWFRQHIxYVFAcjJjU0NzcWFRQHMyY1NDcTFhUUByMWFRQHIyY1NDcjJjU0NzMmNTQ3MxYVFAcHJjU0NyMWFRQHuQQEKAQELQQEPAQELQQEKAQELQQELQQEKAQELQQEPAQELQQEKAQELQQEvgQEIwQEUAQEIwQEIwQEUAQEGQQEHgQE5gQEIwQEUAQEIwQEIwQEUAQEGQQEHgQE8BAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcRoBEXGBARFxgQEBgXERAYFxEQGBcRERcYEFAQGBcRERcYEP7AEBgXERAYFxERFxgQERcYEBEXGBAQGBcRUBEXGBAQGBcRAAIAJAAAAWwCgAB3AIkAAAAVFAcWFRQHFhUUByMmNTQ3IyY1NDcmNTQ3MyY1NDczJjU0NyMWFRQHIxYVFAcWFRQHFhUUBxYVFAczFhUUBzMWFRQHIyY1NDcjJjU0NyMmNTQ3JjU0NyY1NDcmNTQ3MyY1NDczJjU0NzMWFRQHMxYVFAczFhUUBwY1NDcmNTQ3IxYVFAcWFRQHMwFsBAQEBASgBAQeBAQEBB4EBCgEBGQEBCgEBAQEBAQEBCgEBLQEBMgEBCgEBCgEBAQEBAQEBCgEBCgEBKAEBCgEBCgEBEAEBARGBAQEBEYBgBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxEQGBcREBgXERAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBAQGBcREBgXERAYFxGPFxgQERcYEBAYFxEQGBcRAAIAJAAAAWwCMABzAJAAAAAHIxYVFAczFhUUBzMWFRQHIyY1NDcmNTQ3IxYVFAcjFhUUByMmNTQ3IyY1NDcmNTQ3MyY1NDczJjU0NyMmNTQ3MyY1NDczFhUUBzMWFRQHIyY1NDcjFhUUBzMWFRQHMxYVFAczJjU0NyY1NDczFhUUBxYVByY1NDcjJjU0NyMWFRQHIxYVFAcWFRQHMyY1NDcBbAQyBAQeBAQUBARQBAQEBB4EBB4EBIwEBCgEBAQEKAQEKAQEKAQEKAQEeAQEKAQEPAQEUAQEUAQEHgQEMgQEBAQ8BAQEkAQEHgQEHgQEKAQEBARGBAQBAREQGBcREBgXERAYFxERFxgQERcYEBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEQGBcRERcYEBAYFxEQGBcREBgXEREXGBARFxgQEBgXERAYeBEXGBARFxgQEBgXERAYFxEQGBcRERcYEAABAJz/sAD0AoAASQAAEhUUBxYVFAcWFRQHFhUUBxYVFAcWFRQHFhUUBxYVFAcjJjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3JjU0NyY1NDcmNTQ3MxYVFAf0BAQEBAQEBAQEBAQEBAQEUAQEBAQEBAQEBAQEBAQEBAQEBFAEBAIgGBcREBgXERAYFxEQGBcREBgXERAYFxEQGBcREBgXEREXGBARFxgQERcYEBEXGBARFxgQERcYEBEXGBARFxgQERcYEBAYFxEAAAEAJADwAWwCMAA7AAAAFRQHIyY1NDcjJjU0NyMWFRQHIxYVFAcjJjU0NzMmNTQ3MyY1NDczJjU0NzMWFRQHMxYVFAczFhUUBzMBbARQBAQoBARQBAQoBARQBAQoBAQoBAQoBARQBAQoBAQoBAQoATAYFxERFxgQERcYEBAYFxEQGBcRERcYEBEXGBARFxgQERcYEBAYFxEQGBcREBgXEQAB/uQB4P9kAoAAEwAAAhUUByMmNTQ3IyY1NDczFhUUBzOcBFAEBCgEBFAEBCgCIBgXEREXGBARFxgQEBgXEQD//wB0AeAA9AKAAAMAXwGQAAAAAAAAAAkAcgADAAEECQAAAIAAAAADAAEECQABAAoAgAADAAEECQACAA4AigADAAEECQADADAAmAADAAEECQAEABoAyAADAAEECQAFABoA4gADAAEECQAGABoA/AADAAEECQANASABFgADAAEECQAOADQCNgBDAG8AcAB5AHIAaQBnAGgAdAAgADIAMAAxADEALAAgAFQAaABlACAAVgBUADMAMgAzACAAUAByAG8AagBlAGMAdAAgAEEAdQB0AGgAbwByAHMAIAAoAHAAZQB0AGUAcgAuAGgAdQBsAGwAQABvAGkAawBvAGkALgBjAG8AbQApAFYAVAAzADIAMwBSAGUAZwB1AGwAYQByADIALgAwADAAMAA7AFUASwBXAE4AOwBWAFQAMwAyADMALQBSAGUAZwB1AGwAYQByAFYAVAAzADIAMwAgAFIAZQBnAHUAbABhAHIAVgBlAHIAcwBpAG8AbgAgADIALgAwADAAMABWAFQAMwAyADMALQBSAGUAZwB1AGwAYQByAFQAaABpAHMAIABGAG8AbgB0ACAAUwBvAGYAdAB3AGEAcgBlACAAaQBzACAAbABpAGMAZQBuAHMAZQBkACAAdQBuAGQAZQByACAAdABoAGUAIABTAEkATAAgAE8AcABlAG4AIABGAG8AbgB0ACAATABpAGMAZQBuAHMAZQAsACAAVgBlAHIAcwBpAG8AbgAgADEALgAxAC4AIABUAGgAaQBzACAAbABpAGMAZQBuAHMAZQAgAGkAcwAgAGEAdgBhAGkAbABhAGIAbABlACAAdwBpAHQAaAAgAGEAIABGAEEAUQAgAGEAdAA6ACAAaAB0AHQAcAA6AC8ALwBzAGMAcgBpAHAAdABzAC4AcwBpAGwALgBvAHIAZwAvAE8ARgBMAGgAdAB0AHAAOgAvAC8AcwBjAHIAaQBwAHQAcwAuAHMAaQBsAC4AbwByAGcALwBPAEYATAADAAAAAAAA/4QAMgAAAAEAAAAAAAAAAAAAAAAAAAAAAAEAAf//AA8AAQAAAAwAAAAAAAAAAgACAAIANQABAFQAXgABAAEAAAAKABwAHgABREZMVAAIAAQAAAAA//8AAAAAAAAAAQAAAAoAJgAoAAJERkxUAA5sYXRuABgABAAAAAD//wAAAAAAAAAAAAAAAA==
seed.png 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
'@
# The app's background seeds: # a lit bulb
$Seeds = @'
.....####......
...#########...
..#######o##...
.####o###o####.
.#o##o#####o##.
##o###o####o##.
##o###o#####o#.
##o####o###o##.
##o####o###o###
##o#####o###o##
###o####o###o##
.###o###o###o##
..###o###o##o#.
...###o##o##o##
....###o##o###.
.....###o#o####
......#####o##.
........######.
.........####..
...........##..

.....#####.....
....########...
..########o##..
..#o##o###o###.
.##o###o####o##
.##o###o####o##
.#o####o####o##
##o####o####o##
##o#####o###o##
.##o####o###o##
.###o###o###o##
..##o###o###o#.
..##o###o###o#.
...###o##o#o##.
....##o##o#o##.
.....##o#o###..
.....####o####.
.......######..
.......#####...
.........###...

....######.....
...#########...
..########o##..
.##o###o###o##.
.##o###o###o##.
##o####o####o##
##o####o####o##
##o####o####o##
##o####o####o#.
###o###o###o##.
.##o###o###o##.
.##o###o###o##.
..##o##o##o##..
..##o##o##o##..
...##o#o#o##...
...##o#o####...
....###o###....
....#######....
.....#####.....
.......###.....
........#......

......#####.....
....########....
..###o#######...
..##o###o##o##..
.##o####o###o##.
.##o####o###o##.
###o####o####o##
##o####o####o##.
.##o###o####o##.
.##o###o####o##.
.##o###o###o##..
..#o###o###o##..
..##o##o##o###..
..##o##o##o##...
..##o#o##o##....
...###o#o##.....
...###o####.....
...#######......
....#####.......
.....###........
......#.........

.....#####.....
...#########...
..##o########..
.###o###o####..
##o#####o###o#.
##o####o###o###
##o####o####o#.
##o####o####o##
##o####o####o##
##o###o####o###
##o###o###o###.
.#o###o###o##..
.#o##o####o##..
.##o#o##o###...
.##o#o##o##....
..###o#o##.....
.###o#####.....
..######.......
...####........
...###.........

......####.....
...#########...
...##o#######..
.####o###o####.
.##o#####o##o#.
.##o####o###o##
.#o#####o###o##
.##o###o####o##
###o###o####o##
##o###o#####o##
##o###o####o###
##o###o###o###.
.#o##o###o###..
##o##o##o###...
.###o##o###....
####o#o###.....
.##o#####......
.######........
..####.........
..##...........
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
