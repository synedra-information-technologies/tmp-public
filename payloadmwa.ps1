# ==========================================
# Cybersecurity Awareness - Christmas Attack
# ==========================================
# 100 % FAKE: Es werden keine Dateien gelesen, veraendert oder verschluesselt.
# Einzige echte Aktion: Die beiden MP3s werden einmalig nach %USERPROFILE%\ChristmasAttackDemo geladen.
#
# Start:  Start-Demo.cmd doppelklicken
#    oder powershell -ExecutionPolicy Bypass -File .\Christmas-Attack-Demo.ps1
# Tipp:   Einmal vorher starten, damit die MP3s schon lokal liegen.

param(
    [string]$Speaker    = 'Markus',
    [int]$SkullPause    = 15,
    [int]$SpeakerPause  = 8,
    [int]$TipsPause     = 20,
    [int]$WorkshopPause = 10,
    [int]$EndPause      = 60,
    [int]$Volume        = 35,     # Lautstaerke 0-100 (massive.mp3)
    [int]$Volume2       = 50,     # last.mp3 in Prozent von $Volume (50 = halb so laut)
    [switch]$TestAudio            # nur Musik pruefen: -TestAudio
)

###### Funktionen ######

# $r ... Anzahl der Drehungen
function Spinner($r) {
	$Symbols = [string[]]('|','/','-','\')
	$SymbolIndex = [byte] 0
	foreach ($i in 1..$r) {
		if ($SymbolIndex -ge $Symbols.'Count') {$SymbolIndex = [byte] 0}
		Write-Host -NoNewline -Object ("{0}`b" -f $Symbols[$SymbolIndex++])
		Pump
		Start-Sleep -Milliseconds 200
	}
}

# $b/$f ... Hintergrund/Vordergrund Farbe
function Colors($b, $f) {
	$Host.UI.RawUI.BackgroundColor = "$b"
	$Host.UI.RawUI.ForegroundColor = "$f"
}

# $t ... Sleep in sec
function Pause($t) {
	$end = (Get-Date).AddSeconds($t)
	while ((Get-Date) -lt $end) { Pump; Start-Sleep -Milliseconds 100 }
}

function Write-Slow([string]$Text, [int]$Delay = 40) {
	foreach ($c in $Text.ToCharArray()) { Write-Host $c -NoNewline; Pump; Start-Sleep -Milliseconds $Delay }
	Write-Host ''
}

# Mehrzeiligen Text Zeile fuer Zeile ausgeben
function Write-Lines([string]$Text, [int]$Delay = 60) {
	foreach ($l in ($Text -split "`r?`n")) { Write-Host $l; Pump; Start-Sleep -Milliseconds $Delay }
}

# Windows-Nachrichten verarbeiten, damit Musik-Ereignisse (z. B. Ende -> Neustart) ankommen
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName PresentationCore
$script:LoopPlayer = $null
$script:LoopLastPos = [TimeSpan]::Zero
$script:LoopSince   = Get-Date
function Pump {
	[System.Windows.Forms.Application]::DoEvents()
	# Zweite Absicherung fuer die Schleife: steht die Position > 1 s still, ist der Titel zu Ende -> neu starten
	$lp = $script:LoopPlayer
	if ($lp) {
		$pos = $lp.Position
		if ($pos -ne $script:LoopLastPos) { $script:LoopLastPos = $pos; $script:LoopSince = Get-Date }
		elseif (((Get-Date) - $script:LoopSince).TotalSeconds -gt 1 -and $pos -gt [TimeSpan]::Zero) {
			$lp.Position = [TimeSpan]::Zero; $lp.Play()
			$script:LoopLastPos = [TimeSpan]::Zero; $script:LoopSince = Get-Date
		}
	}
}

# MP3 abspielen (liefert $null, wenn die Datei fehlt) - gleicher Player wie im Original
function Start-Music([string]$File, [switch]$Loop, [double]$Factor = 1.0) {
	$path = Join-Path $MusicDir $File
	if (-not (Test-Path $path)) { return $null }
	$p = New-Object System.Windows.Media.MediaPlayer
	if ($Loop) {
		$p.add_MediaEnded({ param($s, $e) $s.Position = [TimeSpan]::Zero; $s.Play() })
	}
	$p.Open([Uri]$path)
	$p.Volume = ($Volume / 100) * $Factor
	$p.Play()
	if ($Loop) { $script:LoopPlayer = $p; $script:LoopLastPos = [TimeSpan]::Zero; $script:LoopSince = Get-Date }
	return $p
}

function Stop-Music($p) {
	if ($p) {
		if ($script:LoopPlayer -eq $p) { $script:LoopPlayer = $null }
		$p.Stop(); $p.Close()
	}
}

###### Vorbereitung: MP3s bereitstellen ######
$MusicDir  = Join-Path $env:USERPROFILE 'ChristmasAttackDemo'   # fester Ablageort, egal von wo das Skript startet
# Skriptordner (leer, wenn per "iwr ... | iex" gestartet)
$ScriptDir = $null
if ($PSScriptRoot) { $ScriptDir = $PSScriptRoot }
elseif ($MyInvocation.MyCommand.Path) { $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path }
# Audio-Test auch bei "iwr ... | iex" moeglich:  $env:DEMO_TESTAUDIO = 1
if ($env:DEMO_TESTAUDIO) { $TestAudio = $true }
if (-not (Test-Path $MusicDir)) { New-Item -ItemType Directory -Path $MusicDir -Force | Out-Null }
$BaseUrl   = 'https://github.com/synedra-information-technologies/tmp-public/raw/refs/heads/main'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'   # macht Invoke-WebRequest in PS 5.1 deutlich schneller

# Echte MP3? (mind. 50 KB und beginnt mit "ID3" oder einem MP3-Frame)
function Test-Mp3([string]$Path) {
	if (-not $Path -or -not (Test-Path $Path)) { return $false }
	$fi = Get-Item $Path
	if ($fi.Length -lt 50KB) { return $false }
	$fs = [IO.File]::OpenRead($Path)
	try { $b = New-Object byte[] 3; [void]$fs.Read($b, 0, 3) } finally { $fs.Close() }
	return (($b[0] -eq 0x49 -and $b[1] -eq 0x44 -and $b[2] -eq 0x33) -or ($b[0] -eq 0xFF -and ($b[1] -band 0xE0) -eq 0xE0))
}

$musicProblems = @()
foreach ($f in 'massive.mp3', 'last.mp3') {
	$dst = Join-Path $MusicDir $f
	if (-not (Test-Mp3 $dst)) {
		Remove-Item $dst -Force -ErrorAction SilentlyContinue
		$local = $null
		if ($ScriptDir) { $local = Join-Path $ScriptDir $f }
		if ($local -and (Test-Mp3 $local)) {
			Copy-Item $local $dst -Force                     # 1. Wahl: MP3 neben dem Skript
		} else {
			try {                                            # 2. Wahl: Download
				Write-Host "Lade $f ..."
				Invoke-WebRequest -Uri "$BaseUrl/$f" -OutFile $dst -UseBasicParsing -ErrorAction Stop
			} catch {}
			if (-not (Test-Mp3 $dst)) {
				Remove-Item $dst -Force -ErrorAction SilentlyContinue
				$musicProblems += $f
			}
		}
	}
}
if ($musicProblems) {
	Write-Warning ("Keine gueltige MP3: {0}" -f ($musicProblems -join ', '))
	Write-Warning "Bitte die Datei(en) nach $MusicDir oder neben das Skript kopieren."
	Write-Host "Demo startet in 10 Sekunden ohne diese Musik (Abbruch: Strg+C) ..."
	Start-Sleep -Seconds 10
}

###### Nur Audio testen: -TestAudio ######
if ($TestAudio) {
	foreach ($f in 'massive.mp3', 'last.mp3') {
		$path = Join-Path $MusicDir $f
		Write-Host ""
		Write-Host "== $f =="
		if (-not (Test-Path $path)) { Write-Host "   fehlt: $path"; continue }
		Write-Host ("   Datei: {0}  ({1:N0} KB)" -f $path, ((Get-Item $path).Length / 1KB))
		$p = New-Object System.Windows.Media.MediaPlayer
		$script:mediaError = $null
		$p.add_MediaFailed({ param($s, $e) $script:mediaError = $e.ErrorException.Message })
		$p.Open([Uri]$path)
		$p.Volume = $Volume / 100
		$p.Play()
		Write-Host "   Spiele 6 Sekunden (Lautstaerke $Volume %) ..."
		Pause 6
		if ($script:mediaError) { Write-Host "   FEHLER: $script:mediaError" -ForegroundColor Red }
		elseif ($p.NaturalDuration.HasTimeSpan) { Write-Host ("   OK, Laenge: {0:mm\:ss}" -f $p.NaturalDuration.TimeSpan) -ForegroundColor Green }
		else { Write-Host "   Keine Laengeninfo - wenn du nichts gehoert hast, laeuft der Player nicht." -ForegroundColor Yellow }
		$p.Stop(); $p.Close()
	}
	return
}

$orig = @{ Bg = $Host.UI.RawUI.BackgroundColor; Fg = $Host.UI.RawUI.ForegroundColor }
$player = $null

try {

###### Seite 1: Logo ######
$logo = @'
    =++*+++***+++++++++++**+****************************++*+++++++++++++++++++++++=+=====++++===------
    +++*+++******+*************************************************+++++++++++++++++++++++*++=======--
    +++*+++**********************#**************++++++=====++************+***+++++++++++++**+========-
    ++***+***********************##**********+==------:::...:-+***************++++++++++++**++======--
    ++**************************####**###**+----::::.::...  ..:=+*******************++++++**++=======-
    ++************************###########*+-::::........    ...:=*******************+++++***++=======-
    ++*********************#############*+=-::::........    ....-+*##*****************+++****++=======
    ++*******************##############*+=-:::.....             :-+*#####**************++****++=======
    +*******#*********#################*=--:.....               .:-+*#######*****************+++======
    +*******##*****###################*+=-::....                ..-=+#########***************++++=====
    ********##****###################*+=--::.....           ..  ..::=*#########**************++++=====
    ********###***##################*++=---::::.            ......::-=*#########*************++++=====
    ********##**###################**+==-:.                      .:::-+*#########************+++++====
    ********###*###################*++=:.      .            .    ...::-+*#########***********+++++====
    ********##*###################*+=:.                               .-+#########***********+++++====
    ********#####################*=:.                                   :+#########**********+++++====
    ********####################*-.                                     .:+########**********+++++++==
    ********###*###############*=:            .                          .-*#######**********+++++====
    ********###*##############*+-.        .                      .        .-+**###***********+++++====
    ********##****#####***+++===:.                               .        .:--==+************++++=====
    +*******##********++===------.                                        .:.:::-=+**********+++======
    +***************+==------::.::.                                       .. . ..:-=+++++****+========
    ++***+********+==----::::::.....                                     .. ..   ..:-=++++**++=======-
    +++**+******+==---:::::..::......... ...  ..     ...    ..  ...    ........ ...::--=++**+========-
    +++*+++***++==---:::::....:.::............::............::............:..:......::::-+**+=======--
    +++*+++***+==---::::::::::::::::::::::::::-::::::::::::::::::::::::::::::::...:::::::=+++========-
    +++*+++**#####**************************************************************************+=======--
    +++*+++*********************************************************************************+========-
    +++*++==+==--------------------------------------------------------------------------=++==-=====--
    =++*+====-::..............:...........:..................:...:...........:.....:.:..:-==-----=----
    ++++==--=-:..........................................................................:-=-:::--===-
    ===+-::---...           ........  .  ... ...  ......    ... ...     .......   .......:---:::::---=
    ---=:::---:..           .......      ... ...     ...    ... .:.      ......   .......:---:...::-=-
    ::-=:..:--:..            .....       ...  ..     ...    ..  ...      ......   .......:---:..::--::

'@

Clear-Host
Colors Black Green
Clear-Host
Pause 4

$logo -split "`r?`n" | ForEach-Object {
    Write-Host $_
    Start-Sleep -Milliseconds 50
}

Spinner 40
Clear-Host

###### Seite 2: "Verschluesselung" ######
$user = "$env:USERPROFILE"

Pause 2
$player = Start-Music 'massive.mp3' -Loop

Write-Host ""
Write-Host "Searching for user data..."
Write-Host ""
Spinner 20
Write-Host "User data found in: $user"
Colors Black Yellow
Write-Host ""
Spinner 30
Write-Host "--- Starting encryption engine ---"
Spinner 20

foreach ($i in 1..550) {
    Write-Host "$([Math]::Floor($i * 0.1818181818182 * 100)/100)%"
    Pump
    Start-Sleep -Milliseconds 10
}

Spinner 20

###### Seite 3: Totenkopf ######
Colors DarkRed White
Clear-Host
$skull = @'

                         ___________________
                      .-'                   '-.
                    .'                         '.
                   /                             \
                  |     .-----.       .-----.     |
                  |    /       \     /       \    |
                  |   |    O    |   |    O    |   |
                  |    \       /     \       /    |
                   \    '-----'   ^   '-----'    /
                    '.           / \           .'
                      '.        /___\        .'
                        |                   |
                        |  |_|_|_|_|_|_|_|  |
                        |  |_|_|_|_|_|_|_|  |
                         '-.______________.-'

'@
Write-Lines $skull 40
Write-Host '        ==============================================' -ForegroundColor Yellow
Write-Host '              DIESER PC WURDE INFIZIERT!' -ForegroundColor Yellow
Write-Host '        ==============================================' -ForegroundColor Yellow
Write-Host ''
Write-Host '        Ihre Daten wurden verschluesselt.'
Write-Host ''
Write-Host '        Liefern Sie innerhalb von 48 Stunden mind. 500 g Gummibaerchen'
Write-Host '        (NUR DIE ROTEN!) zu ITI !!!'
Write-Host ''
Write-Host '        Andernfalls werden alle Ihre Dateien'
Write-Host '        unwiderruflich in Comic Sans formatiert.'
Pause $SkullPause

###### Seite 4: Markus ######
Colors Black White
Clear-Host
Write-Host ''
Write-Slow '   Moment....' 120
Pause 2
Write-Host ''
Write-Slow '   Nicht DIESER PC wurde infiziert ...' 60
Pause 1
Write-Slow ("   ... sondern {0}." -f $Speaker) 60
Pause 2
Write-Host ''
$sick = @'
     #   #    ###    #####   ####    ####   #   #   ###    #
     #   #   #   #     #    #       #       #   #    #     #
     #####   #####     #     ###    #       #####    #     #
     #   #   #   #     #        #   #       #   #    #
     #   #   #   #     #    ####     ####   #   #   ###    #

                 .-""""""-.          *    .   *
               .'          '.     .    *        .
              /   >      <   \  ~~~~~~~~~~~~~~~~~~~~~
             |                |    *   .    *    .
              \      (O)     /  ~~~~~~~~~~~~~~~~~~~~~
               '.          .'     .      *     .
                 '-......-'
'@
Write-Lines $sick 80
Pause 1.5


Write-Host "`n"
$Host.UI.RawUI.ForegroundColor = 'Red'
Write-Slow ("   {0}.exe reagiert nicht." -f $Speaker)
Start-Sleep -Milliseconds 1200
Write-Host ''
$Host.UI.RawUI.ForegroundColor = 'Cyan'
Write-Slow '   Ursache: Virus. Diesmal ein echtes.'
Start-Sleep -Milliseconds 600
Write-Slow '   Stimme wurde in Quarantaene verschoben.'
Pause $SpeakerPause

Stop-Music $player        # erste Musik endet nach "HATSCHI"
$player = $null

###### Seite 5: Musik + Empfehlungen ######
Colors Black Green
Clear-Host
$Today = Get-Date
$Christmas = Get-Date -Year $Today.Year -Month 12 -Day 24
$DaysLeft = ($Christmas.Date - $Today.Date).Days

Pause 2
$player = Start-Music 'last.mp3' -Factor ($Volume2 / 100)
Pause 4

Colors Black Red
Write-Host ""
Write-Host "============================================================"
Write-Host ""
Write-Host "                        Don't panic!"
Write-Host "           It's only $DaysLeft days until Christmas!"
Write-Host ""
Write-Host "============================================================"
Pause 5
Colors Black Yellow
Write-Host ""
Write-Host ""
Write-Host "============================================================"
Write-Host "       SICHERHEIT BEGINNT BEI JEDEM EINZELNEN!"
Write-Host "============================================================"
Write-Host ""
Write-Host "USB-GERAETE"
Write-Host "    Schliesse niemals unbekannte USB-Geraete an."
Write-Host "    Auch Kabel koennen manipuliert sein."
Write-Host ""
Write-Host "LINKS & ANHAENGE"
Write-Host "    Oeffne keine verdaechtigen Links oder Dateien."
Write-Host "    Pruefe Absender und Zieladresse."
Write-Host ""
Write-Host "PASSWOERTER"
Write-Host "    Verwende starke Passwoerter."
Write-Host "    Nutze den Passwortmanager und MFA."
Write-Host ""
Write-Host "MELDEN STATT IGNORIEREN"
Write-Host "    Melde verdaechtige Aktivitaeten sofort bei ITI."
Write-Host "    Auch wenn du selbst einen Fehler gemacht hast!"
Write-Host ""
Write-Host "BILDSCHIRM SPERREN"
Write-Host "    Sperre immer deinen PC."
Pause $TipsPause
Colors Black Green
Write-Host ""
Write-Host "============================================================"
Write-Host "  AUSBLICK Q1 2027: LIVE-DEMO & WORKSHOP"
Write-Host "  USB-Security & Hacking-Gadgets zum Anfassen"
Write-Host "  (BadUSB, manipulierte Kabel, Keylogger & Co.)"
Write-Host "============================================================"
Pause $WorkshopPause
Colors Black Red
Write-Host ""
Write-Host "============================================================"
Write-Host ""
Write-Host "       Frohe Weihnachten wuenschen euch eure ITIs."
Write-Host ""
Write-Host "============================================================"
Write-Host ""
Write-Host "  (Keine Sorge: Auf diesem PC wurde keine Datei veraendert.)" -ForegroundColor DarkGray

###### Ende ######
Pause $EndPause                                   # Mindest-Standzeit, Tasten werden ignoriert
try   { $Host.UI.RawUI.FlushInputBuffer() } catch {}  # zwischendurch gedrueckte Tasten verwerfen
Write-Host "  [ Beliebige Taste zum Beenden ]" -ForegroundColor DarkGray
try   { $null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown') }
catch { $null = Read-Host }

}
finally {
	Stop-Music $player
	$Host.UI.RawUI.BackgroundColor = $orig.Bg
	$Host.UI.RawUI.ForegroundColor = $orig.Fg
	Clear-Host
}
