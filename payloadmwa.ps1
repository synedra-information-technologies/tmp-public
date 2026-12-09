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
    [int]$Volume        = 0.35      # Lautstaerke 0-100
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
	foreach ($c in $Text.ToCharArray()) { Write-Host $c -NoNewline; Start-Sleep -Milliseconds $Delay }
	Write-Host ''
}

# Mehrzeiligen Text Zeile fuer Zeile ausgeben
function Write-Lines([string]$Text, [int]$Delay = 60) {
	foreach ($l in ($Text -split "`r?`n")) { Write-Host $l; Pump; Start-Sleep -Milliseconds $Delay }
}

# Windows-Nachrichten verarbeiten, damit Musik-Ereignisse (z. B. Ende -> Neustart) ankommen
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName PresentationCore
function Pump { [System.Windows.Forms.Application]::DoEvents() }

# MP3 abspielen (liefert $null, wenn die Datei fehlt) - gleicher Player wie im Original
function Start-Music([string]$File, [switch]$Loop) {
	$path = Join-Path $MusicDir $File
	if (-not (Test-Path $path)) { return $null }
	try {
		$p = New-Object System.Windows.Media.MediaPlayer
		$p.settings.autoStart = $false
		$p.settings.volume = $Volume
		$p.settings.setMode('loop', [bool]$Loop)
		$p.URL = $path
		$p.controls.play()
		return $p
	} catch {
		# Fallback, falls WMP nicht installiert ist (spielt ohne Schleife)
		Add-Type -AssemblyName PresentationCore
		$p = New-Object System.Windows.Media.MediaPlayer
		$p.Open($path)
		$p.Volume = $Volume / 100
		$p.Play()
		return $p
	}
	$p.Open([Uri]$path)
	$p.Volume = $Volume / 100
	$p.Play()
	return $p
}

function Stop-Music($p) {
	if ($p) { $p.Stop(); $p.Close() }
}

###### Vorbereitung: MP3s lokal herunterladen ######
$MusicDir  = Join-Path $env:USERPROFILE 'ChristmasAttackDemo'   # fester Ablageort, egal von wo das Skript startet
if (-not (Test-Path $MusicDir)) { New-Item -ItemType Directory -Path $MusicDir -Force | Out-Null }
$BaseUrl   = 'https://github.com/synedra-information-technologies/tmp-public/raw/refs/heads/main'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
foreach ($f in 'massive.mp3', 'last.mp3') {
	$dst = Join-Path $MusicDir $f
	if (-not (Test-Path $dst)) {
		try {
			Write-Host "Lade $f ..."
			Invoke-WebRequest -Uri "$BaseUrl/$f" -OutFile $dst -UseBasicParsing -ErrorAction Stop
		} catch {
			Write-Warning "$f konnte nicht geladen werden - Demo laeuft ohne diese Musik."
		}
	}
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

Stop-Music $player
$player = $null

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
Start-Sleep -Milliseconds 1500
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

###### Seite 5: Musik + Empfehlungen ######
Colors Black Green
Clear-Host
$Today = Get-Date
$Christmas = Get-Date -Year $Today.Year -Month 12 -Day 24
$DaysLeft = ($Christmas.Date - $Today.Date).Days

Pause 2
$player = Start-Music 'last.mp3'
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
