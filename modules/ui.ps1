function Invoke-OptimizeUI {
    Write-Section "4/8 · UI — Nettoyage de l'interface et accélération visuelle"

    Write-Step "Désactivation de Bing dans la recherche du menu Démarrer..."
    Ensure-RegistryKey -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer"
    Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1

    Write-Step "Désactivation des animations de fenêtres..."
    Ensure-RegistryKey -Path "HKCU:\Control Panel\Desktop"
    Ensure-RegistryKey -Path "HKCU:\Control Panel\Desktop\WindowMetrics"
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" -Value ([byte[]](0x90,0x12,0x03,0x80,0x10,0x00,0x00,0x00))
    Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value 0

    Write-Step "Désactivation de la transparence (libère du GPU)..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0

    Write-Step "Activation des miniatures et désactivation des ombres superflues..."
    $visualFX = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects"
    Ensure-RegistryKey -Path $visualFX
    Set-ItemProperty -Path $visualFX -Name "VisualFXSetting" -Value 3

    Write-Step "Désactivation du menu contextuel plein écran (Win 11 → retour menu classique)..."
    $clsid = "{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
    $regPath = "HKCU:\Software\Classes\CLSID\$clsid\InprocServer32"
    Ensure-RegistryKey -Path $regPath
    Set-ItemProperty -Path $regPath -Name "(Default)" -Value ""

    Write-Step "Désactivation du délai de démarrage des applications au boot..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Name "StartupDelayInMSec" -Value 0

    Write-Step "Désactivation des Tips et suggestions au démarrage..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" -Name "ScoobeSystemSettingEnabled" -Value 0

    Write-OK "Interface : OK"
}
