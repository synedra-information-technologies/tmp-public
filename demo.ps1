# ==========================================
# Cybersecurity Awareness - Christmas Attack
# ==========================================

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
# download mp3 file if not exists
$songPath = Join-Path $ScriptDir "massive.mp3"
iwr https://raw.githubusercontent.com/synedra-information-technologies/tmp-public/refs/heads/main/massive.mp3 -OutFile $songPath
$songPath = Join-Path $ScriptDir "last.mp3"
iwr https://raw.githubusercontent.com/synedra-information-technologies/tmp-public/refs/heads/main/last.mp3 -OutFile $songPath



###### Funktionen ######
###### Funktionen ######

# $r ... Anzahl der Drehungen
function Spinner($r) {
	$Symbols = [string[]]('|','/','-','\')
	$SymbolIndex = [byte] 0
	foreach ($i in 1..$r) {
		if ($SymbolIndex -ge $Symbols.'Count') {$SymbolIndex = [byte] 0}
		Write-Host -NoNewline -Object ("{0}`b" -f $Symbols[$SymbolIndex++])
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
 Start-Sleep -Seconds $t	
}

## $h/$t ... Tonhoehe in Hz/Dauer in ms
#function Beep($h, $t) {
#	[Console]::Beep($h,$t)
#}

## Speech Engine
#Add-Type -AssemblyName System.Speech
#$Speech = New-Object System.Speech.Synthesis.SpeechSynthesizer
#
## German voice, if installed
#$GermanVoice = $Speech.GetInstalledVoices() |
#    Where-Object { $_.VoiceInfo.Culture.Name -eq "de-DE" } |
#    Select-Object -First 1
#
#if ($GermanVoice) {
#    $Speech.SelectVoice($GermanVoice.VoiceInfo.Name)
#}
#
#$Speech.Rate = 0
#$Speech.Volume = 100

#$Speech.Speak("Hallo. Keine Panik Markus. Das war nur eine Simulation. Aber denke immer daran: Auch ein USB-Kabel kann ein Angriffswerkzeug sein.")



# ==========================================
# Cybersecurity Awareness - Christmas Attack
# ==========================================

###### Seite 1 ######
###### Seite 1 ######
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
Pause 4

$logo -split "`r?`n" | ForEach-Object {
    Write-Host $_
    Start-Sleep -Milliseconds 50
}

Spinner 40
Clear-Host

###### Seite 2 ######
###### Seite 2 ######
$user = "$env:USERPROFILE"

Pause 2

###### Audio ######
###### Audio ######
Add-Type -AssemblyName PresentationCore
$player = New-Object System.Windows.Media.MediaPlayer
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$songPath = Join-Path $ScriptDir "massive.mp3"
$player.Open($songPath)
$player.Volume = 1.0
$player.Play()
###### Audio ######
###### Audio ######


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
    Start-Sleep -Milliseconds 10
}

Write-Host ""
Spinner 20
Write-Host "--- Encryption task acknowledged ---"
Spinner 40
Clear-Host

###### Seite 3 ######
###### Seite 3 ######
Colors Black Green
$Now = Get-Date
Write-Host ""
Write-Host "Gathering data. Waiting for C2 response..."
Write-Host ""
Spinner 20

###### Bild ######
###### Bild ######
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
# Verzeichnis des aktuellen PS1-Skripts
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImagePath = Join-Path $ScriptDir "wanna.png"
# Bild laden
$Image = [System.Drawing.Image]::FromFile($ImagePath)
# Fenster erstellen
$Form = New-Object System.Windows.Forms.Form
$Form.Text = ""
$Form.FormBorderStyle = "None"
$Form.StartPosition = "Manual"
$Form.TopMost = $true
$Form.ShowInTaskbar = $false
$Form.BackColor = [System.Drawing.Color]::Black
$Form.ClientSize = New-Object System.Drawing.Size(900, 680)
# Position: rechts oben
$Screen = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$Form.Location = New-Object System.Drawing.Point(
    ($Screen.Right - $Form.Width - 20),
    ($Screen.Top + 20)
)
# Bildanzeige
$Picture = New-Object System.Windows.Forms.PictureBox
$Picture.Dock = "Fill"
$Picture.SizeMode = "Zoom"
$Picture.Image = $Image
$Form.Controls.Add($Picture)
# Fenster anzeigen
$Form.Show()
$Form.Refresh()
# Ereignisse verarbeiten, während das Hauptskript weiterläuft
[System.Windows.Forms.Application]::DoEvents()
###### Bild ######
###### Bild ######

Pause 5
Colors Black Yellow
Write-Host "BTC wallet address stored:"
Write-Host "$user\SoLongAndThanksForAllTheFish.txt"
Write-Host ""
Spinner 20
Write-Host "--- Task Completed at $Now ---"
Pause 8

###### Bild ######
###### Bild ######
$Form.Close()
$Image.Dispose()
$Form.Dispose()
###### Bild ######
###### Bild ######

###### Audio ######
###### Audio ######
$player.Stop()
$player.Close()
###### Audio ######
###### Audio ######


Clear-Host


###### Seite 4 ######
###### Seite 4 ######
$Today = Get-Date
$Christmas = Get-Date -Year $Today.Year -Month 12 -Day 24
$DaysLeft = ($Christmas.Date - $Today.Date).Days

Pause 2
###### Audio ######
###### Audio ######
Add-Type -AssemblyName PresentationCore
$player = New-Object System.Windows.Media.MediaPlayer
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$songPath = Join-Path $ScriptDir "last.mp3"
$player.Open($songPath)
$player.Volume = 1.0
$player.Play()
###### Audio ######
###### Audio ######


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
Pause 7
Colors Black Red
Write-Host ""
Write-Host ""
Write-Host "============================================================"
Write-Host ""
Write-Host "       Frohe Weihnachten wuenschen euch eure ITIs."
Write-Host ""
Write-Host "============================================================"
Write-Host ""

###### Ende ######
Pause 60
$player.Stop()
$player.Close()
exit

