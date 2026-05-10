function Invoke-OptimizeSystem {
    Write-Section "7/8 · SYSTÈME — Tweaks registre et paramètres avancés"

    Write-Step "Désactivation de Windows Defender SmartScreen (pour utilisateurs avancés)..."
    Write-Host "  [!] SmartScreen NON désactivé (commenté par sécurité — décommentez si souhaité)" -ForegroundColor DarkYellow

    Write-Step "Désactivation des notifications de mise à jour Windows intempestives..."
    Ensure-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
    Ensure-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "NoAutoRebootWithLoggedOnUsers" -Value 1

    Write-Step "Désactivation du redémarrage automatique après mise à jour..."
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "DisableWindowsUpdateAccess" -Value 0
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "AUOptions" -Value 2

    Write-Step "Accélération de l'arrêt du système..."
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control" -Name "WaitToKillServiceTimeout" -Value "2000"
    Ensure-RegistryKey -Path "HKCU:\Control Panel\Desktop"
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "WaitToKillAppTimeout" -Value "2000"
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "HungAppTimeout" -Value "1000"
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "AutoEndTasks" -Value "1"

    Write-Step "Désactivation de GameDVR/GameBar (réduit overhead jeu)..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR"
    Ensure-RegistryKey -Path "HKCU:\System"
    Ensure-RegistryKey -Path "HKCU:\System\GameConfigStore"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0
    Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0

    Write-Step "Activation du mode jeu Windows..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\GameBar"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 1
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 1

    Write-Step "Nettoyage des fichiers temporaires..."
    Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-OK "Temp nettoyé"
}
