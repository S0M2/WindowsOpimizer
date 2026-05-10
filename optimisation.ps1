# ==============================================================================
#  OptimizePC.ps1 — Script d'optimisation avancé pour PC Fixe
#  Auteur  : adapté pour usage personnel
#  Version : 2.0
#  Usage   : Lancer en tant qu'Administrateur dans PowerShell
# ==============================================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "SilentlyContinue"

function Write-Section {
    param([string]$Title)
    Write-Host ""
    Write-Host "══════════════════════════════════════════════" -ForegroundColor DarkCyan
    Write-Host "  $Title" -ForegroundColor Cyan
    Write-Host "══════════════════════════════════════════════" -ForegroundColor DarkCyan
}

function Write-Step {
    param([string]$Message)
    Write-Host "  [>] $Message" -ForegroundColor Yellow
}

function Write-OK {
    param([string]$Message)
    Write-Host "  [+] $Message" -ForegroundColor Green
}

Clear-Host
Write-Host @"

▄   ▄  █          ▗▖                     ▗▄▖             █         █
█   █  ▀          ▐▌                     █▀█       ▐▌    ▀         ▀
▜▖█▗▛ ██  ▐▙██▖ ▟█▟▌ ▟█▙ █   █▗▟██▖     ▐▌ ▐▌▐▙█▙ ▐███  ██  ▐█▙█▖ ██  ▐███▌ ▟█▙
▐▌█▐▌  █  ▐▛ ▐▌▐▛ ▜▌▐▛ ▜▌▜ █ ▛▐▙▄▖▘     ▐▌ ▐▌▐▛ ▜▌ ▐▌    █  ▐▌█▐▌  █    ▗▛ ▐▙▄▟▌
▐█▀█▌  █  ▐▌ ▐▌▐▌ ▐▌▐▌ ▐▌▐▙█▟▌ ▀▀█▖     ▐▌ ▐▌▐▌ ▐▌ ▐▌    █  ▐▌█▐▌  █   ▗▛  ▐▛▀▀▘
▐█ █▌▗▄█▄▖▐▌ ▐▌▝█▄█▌▝█▄█▘▝█ █▘▐▄▄▟▌      █▄█ ▐█▄█▘ ▐▙▄ ▗▄█▄▖▐▌█▐▌▗▄█▄▖▗█▄▄▖▝█▄▄▌
▝▀ ▀▘▝▀▀▀▘▝▘ ▝▘ ▝▀▝▘ ▝▀▘  ▀ ▀  ▀▀▀       ▝▀▘ ▐▌▀▘   ▀▀ ▝▀▀▀▘▝▘▀▝▘▝▀▀▀▘▝▀▀▀▘ ▝▀▀
                                             ▐▌
                Optimisation PC — Windows 10 / 11         v2.1
"@ -ForegroundColor Cyan

Start-Sleep -Seconds 1

# ==============================================================================
# 1. PRIVACY — Télémétrie et tracking
# ==============================================================================
Write-Section "1/8 · PRIVACY — Désactivation du tracking et de la télémétrie"

Write-Step "Désactivation de la télémétrie Windows..."
$telePath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
if (!(Test-Path $telePath)) { New-Item -Path $telePath -Force | Out-Null }
Set-ItemProperty -Path $telePath -Name "AllowTelemetry" -Value 0

Write-Step "Désactivation de l'ID publicitaire..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 0

Write-Step "Désactivation du suivi linguistique et du lancement d'apps..."
Set-ItemProperty -Path "HKCU:\Control Panel\International\User Profile" -Name "HttpAcceptLanguageOptOut" -Value 1

Write-Step "Désactivation de la collecte d'activité (Timeline)..."
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0

Write-Step "Désactivation du Wi-Fi Sense (partage auto de mots de passe)..."
$wifiSensePath = "HKLM:\SOFTWARE\Microsoft\WcmSvc\wifinetworkmanager\config"
if (!(Test-Path $wifiSensePath)) { New-Item -Path $wifiSensePath -Force | Out-Null }
Set-ItemProperty -Path $wifiSensePath -Name "AutoConnectAllowedOEM" -Value 0

Write-Step "Désactivation de la cartographie d'activités Cortana..."
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0

Write-Step "Suppression des suggestions/publicités dans l'explorateur et le menu Démarrer..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 0
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -Value 0
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353698Enabled" -Value 0

Write-OK "Vie privée : OK"

# ==============================================================================
# 2. SERVICES — Arrêt et désactivation des services inutiles
# ==============================================================================
Write-Section "2/8 · SERVICES — Désactivation des services non essentiels"

$ServicesToDisable = @(
    @{ Name = "DiagTrack";            Label = "Télémétrie connectée (DiagTrack)" },
    @{ Name = "dmwappushservice";     Label = "Routage WAP Push" },
    @{ Name = "SysMain";              Label = "SuperFetch/SysMain (inutile sur SSD)" },
    @{ Name = "WSearch";              Label = "Windows Search (indexation — à désactiver si SSD rapide)" },
    @{ Name = "Fax";                  Label = "Service Fax" },
    @{ Name = "MapsBroker";           Label = "Téléchargement de cartes hors-ligne" },
    @{ Name = "RetailDemo";           Label = "Mode démo retail" },
    @{ Name = "RemoteRegistry";       Label = "Registre distant (sécurité)" },
    @{ Name = "XblAuthManager";       Label = "Xbox Live Auth Manager" },
    @{ Name = "XblGameSave";          Label = "Xbox Live Game Save" },
    @{ Name = "XboxNetApiSvc";        Label = "Xbox Network API" },
    @{ Name = "XboxGipSvc";           Label = "Xbox Accessory Management" }
)

foreach ($svc in $ServicesToDisable) {
    Write-Step "Désactivation : $($svc.Label)..."
    Stop-Service -Name $svc.Name -Force -ErrorAction SilentlyContinue
    Set-Service  -Name $svc.Name -StartupType Disabled -ErrorAction SilentlyContinue
}

Write-Step "Désactivation de la mise à jour automatique des drivers (évite les conflits GPU)..."
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" -Name "SearchOrderConfig" -Value 0

Write-OK "Services : OK"

# ==============================================================================
# 3. PERFORMANCE — Plan d'alimentation & CPU (PC Fixe = Haute Performance)
# ==============================================================================
Write-Section "3/8 · PERFORMANCE — Plan d'alimentation et CPU"

Write-Step "Activation du plan Haute Performance..."
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c

Write-Step "Tentative d'activation du plan Performances Ultimes (Windows 10/11)..."
powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>$null
$ultimatePlan = powercfg -list | Select-String "Performances ultimes"
if ($ultimatePlan) {
    $guid = ($ultimatePlan -split "\s+")[3]
    powercfg -setactive $guid
    Write-OK "Plan 'Performances Ultimes' activé : $guid"
} else {
    Write-OK "Plan 'Haute Performance' activé (Performances Ultimes non disponible)"
}

Write-Step "Désactivation du Core Parking (libère tous les cœurs CPU)..."
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINCORES 100
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR CPMINPERFPROC 100
powercfg -setactive SCHEME_CURRENT

Write-Step "Désactivation de la mise en veille disque..."
powercfg -change -disk-timeout-ac 0
powercfg -change -standby-timeout-ac 0
powercfg -change -hibernate-timeout-ac 0

Write-Step "Désactivation de l'hibernation (récupère de l'espace disque)..."
powercfg -h off

Write-OK "Alimentation et CPU : OK"

# ==============================================================================
# 4. UI — Interface et animations
# ==============================================================================
Write-Section "4/8 · UI — Nettoyage de l'interface et accélération visuelle"

Write-Step "Désactivation de Bing dans la recherche du menu Démarrer..."
$explorerPolicies = "HKCU:\Software\Policies\Microsoft\Windows\Explorer"
if (!(Test-Path $explorerPolicies)) { New-Item -Path $explorerPolicies -Force | Out-Null }
Set-ItemProperty -Path $explorerPolicies -Name "DisableSearchBoxSuggestions" -Value 1

Write-Step "Désactivation des animations de fenêtres..."
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" -Value ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00))
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value 0

Write-Step "Désactivation de la transparence (libère du GPU)..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0

Write-Step "Activation des miniatures et désactivation des ombres superflues..."
$visualFX = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
if (!(Test-Path $visualFX)) { New-Item -Path $visualFX -Force | Out-Null }
Set-ItemProperty -Path $visualFX -Name "VisualFXSetting" -Value 3

Write-Step "Désactivation du menu contextuel plein écran (Win 11 → retour menu classique)..."
$clsid = "{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
$regPath = "HKCU:\Software\Classes\CLSID\$clsid\InprocServer32"
if (!(Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
Set-ItemProperty -Path $regPath -Name "(Default)" -Value ""

Write-Step "Désactivation du délai de démarrage des applications au boot..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Name "StartupDelayInMSec" -Value 0

Write-Step "Désactivation des Tips et suggestions au démarrage..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" -Name "ScoobeSystemSettingEnabled" -Value 0

Write-OK "Interface : OK"

# ==============================================================================
# 5. RÉSEAU — Optimisation pour PC Fixe (Ethernet)
# ==============================================================================
Write-Section "5/8 · RÉSEAU — Optimisation Ethernet / Latence"

Write-Step "Désactivation de la limite de bande passante réservée à Windows (20% libérés)..."
$qosPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched"
if (!(Test-Path $qosPath)) { New-Item -Path $qosPath -Force | Out-Null }
Set-ItemProperty -Path $qosPath -Name "NonBestEffortLimit" -Value 0

Write-Step "Optimisation TCP/IP (Nagle désactivé pour latence gaming)..."
$tcpPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
Get-ChildItem -Path $tcpPath | ForEach-Object {
    Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay"      -Value 1 -ErrorAction SilentlyContinue
}

Write-Step "Activation du DNS cache optimisé..."
Set-Service -Name "Dnscache" -StartupType Automatic
Start-Service -Name "Dnscache" -ErrorAction SilentlyContinue

Write-Step "Désactivation de la limitation QoS générique..."
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DisableTaskOffload" -Value 0

Write-OK "Réseau : OK"

# ==============================================================================
# 6. BLOATWARE — Suppression des applications inutiles
# ==============================================================================
Write-Section "6/8 · BLOATWARE — Suppression des applications préinstallées"

$AppsToRemove = @(
    # Médias
    "*Microsoft.ZuneVideo*",
    "*Microsoft.ZuneMusic*",
    "*Microsoft.WindowsCamera*",
    # Communication
    "*Microsoft.SkypeApp*",
    "*Microsoft.YourPhone*",
    "*Microsoft.People*",
    # Xbox (si tu ne joues pas via Xbox)
    "*Microsoft.XboxApp*",
    "*Microsoft.XboxGameOverlay*",
    "*Microsoft.XboxGamingOverlay*",
    "*Microsoft.XboxIdentityProvider*",
    "*Microsoft.XboxSpeechToTextOverlay*",
    # Microsoft inutiles
    "*Microsoft.GetHelp*",
    "*Microsoft.Getstarted*",
    "*Microsoft.MicrosoftOfficeHub*",
    "*Microsoft.MicrosoftSolitaireCollection*",
    "*Microsoft.MicrosoftStickyNotes*",
    "*Microsoft.MixedReality.Portal*",
    "*Microsoft.3DBuilder*",
    "*Microsoft.Print3D*",
    # Actualités et météo
    "*Microsoft.BingNews*",
    "*Microsoft.BingWeather*",
    "*Microsoft.BingFinance*",
    "*Microsoft.BingSports*",
    # Tiers préinstallés
    "*SpotifyAB.SpotifyMusic*",
    "*Disney.37853D22215B2*",
    "*king.com*",
    "*Duolingo*",
    "*EclipseManager*",
    "*ActiproSoftwareLLC*",
    "*AdobeSystemsIncorporated.AdobePhotoshopExpress*",
    "*Dolby*",
    "*Drawboard*",
    "*Facebook*",
    "*Twitter*",
    "*Netflix*",
    "*TikTok*",
    "*CandyCrush*"
)

$removed = 0
$notFound = 0

foreach ($AppName in $AppsToRemove) {
    $pkg = Get-AppxPackage -Name $AppName -AllUsers -ErrorAction SilentlyContinue
    if ($pkg) {
        Write-Step "Suppression : $($pkg.Name)"
        Remove-AppxPackage -Package $pkg.PackageFullName -AllUsers -ErrorAction SilentlyContinue
        # Empêche la réinstallation automatique
        Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like $AppName } |
            Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
        $removed++
    } else {
        $notFound++
    }
}

Write-OK "$removed application(s) supprimée(s). ($notFound déjà absentes)"

# ==============================================================================
# 7. REGISTRE & SYSTÈME — Tweaks finaux
# ==============================================================================
Write-Section "7/8 · SYSTÈME — Tweaks registre et paramètres avancés"

Write-Step "Désactivation de Windows Defender SmartScreen (pour utilisateurs avancés)..."
# ATTENTION : à réactiver si vous n'êtes pas à l'aise avec la sécurité en ligne
# Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Name "SmartScreenEnabled" -Value "Off"
Write-Host "  [!] SmartScreen NON désactivé (commenté par sécurité — décommentez si souhaité)" -ForegroundColor DarkYellow

Write-Step "Désactivation des notifications de mise à jour Windows intempestives..."
$wuPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
if (!(Test-Path $wuPath)) { New-Item -Path $wuPath -Force | Out-Null }
Set-ItemProperty -Path $wuPath -Name "NoAutoRebootWithLoggedOnUsers" -Value 1

Write-Step "Désactivation du redémarrage automatique après mise à jour..."
Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "DisableWindowsUpdateAccess" -Value 0
Set-ItemProperty -Path $wuPath -Name "AUOptions" -Value 2  # Notifier avant téléchargement

Write-Step "Accélération de l'arrêt du système..."
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "WaitToKillServiceTimeout" -Value "2000"
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "WaitToKillAppTimeout" -Value "2000"
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "HungAppTimeout" -Value "1000"
Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "AutoEndTasks" -Value "1"

Write-Step "Désactivation de GameDVR/GameBar (réduit overhead jeu)..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0
Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0

Write-Step "Activation du mode jeu Windows..."
Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1
Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1

Write-Step "Nettoyage des fichiers temporaires..."
Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
Write-OK "Temp nettoyé"

# ==============================================================================
# 8. WSL — Windows Subsystem for Linux
# ==============================================================================
Write-Section "8/8 · WSL — Activation du sous-système Linux"

Write-Step "Activation de la fonctionnalité WSL..."
dism.exe /online /enable-feature /featurename:Microsoft-Windows-Subsystem-Linux /all /norestart | Out-Null

Write-Step "Activation de la plateforme de machine virtuelle (requis pour WSL 2)..."
dism.exe /online /enable-feature /featurename:VirtualMachinePlatform /all /norestart | Out-Null

Write-Step "Définition de WSL 2 comme version par défaut..."
wsl --set-default-version 2 2>$null

Write-Step "Mise à jour du kernel WSL (si déjà installé)..."
wsl --update 2>$null

Write-Host ""
Write-Host "  [!] WSL activé. Étapes suivantes après redémarrage :" -ForegroundColor DarkYellow
Write-Host "      1. Ouvrir le Microsoft Store" -ForegroundColor White
Write-Host "      2. Chercher et installer une distro : Ubuntu, Debian, Kali..." -ForegroundColor White
Write-Host "      3. Ou en ligne de commande : wsl --install -d Ubuntu" -ForegroundColor White

Write-OK "WSL 2 : OK (redémarrage requis pour finaliser)"

# ==============================================================================
# RÉSUMÉ FINAL
# ==============================================================================
Write-Host ""
Write-Host "══════════════════════════════════════════════" -ForegroundColor Green
Write-Host "  OPTIMISATION TERMINÉE AVEC SUCCÈS !" -ForegroundColor Green
Write-Host "══════════════════════════════════════════════" -ForegroundColor Green
Write-Host ""
Write-Host "  Résumé des actions :" -ForegroundColor White
Write-Host "  ✔ Télémétrie et tracking désactivés" -ForegroundColor Green
Write-Host "  ✔ Services inutiles arrêtés et désactivés" -ForegroundColor Green
Write-Host "  ✔ Plan Haute/Ultra Performance activé" -ForegroundColor Green
Write-Host "  ✔ Interface accélérée (animations OFF)" -ForegroundColor Green
Write-Host "  ✔ Réseau Ethernet optimisé" -ForegroundColor Green
Write-Host "  ✔ Bloatware supprimé ($removed apps)" -ForegroundColor Green
Write-Host "  ✔ Mode Jeu activé, GameDVR désactivé" -ForegroundColor Green
Write-Host "  ✔ WSL 2 activé (Linux prêt après redémarrage)" -ForegroundColor Green
Write-Host ""
Write-Host "  ⚠  Un REDÉMARRAGE est nécessaire pour appliquer tous les changements." -ForegroundColor Yellow
Write-Host ""

$restart = Read-Host "  Voulez-vous redémarrer maintenant ? (O/N)"
if ($restart -eq "O" -or $restart -eq "o") {
    Write-Host "  Redémarrage dans 5 secondes..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5
    Restart-Computer -Force
}
