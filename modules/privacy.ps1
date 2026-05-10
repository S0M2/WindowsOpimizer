function Invoke-OptimizePrivacy {
    Write-Section "1/8 · PRIVACY — Désactivation du tracking et de la télémétrie"

    Write-Step "Désactivation de la télémétrie Windows..."
    $telePath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection"
    Ensure-RegistryKey -Path $telePath
    Set-ItemProperty -Path $telePath -Name "AllowTelemetry" -Value 0

    Write-Step "Désactivation de l'ID publicitaire..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 0

    Write-Step "Désactivation du suivi linguistique et du lancement d'apps..."
    Ensure-RegistryKey -Path "HKCU:\Control Panel\International\User Profile"
    Set-ItemProperty -Path "HKCU:\Control Panel\International\User Profile" -Name "HttpAcceptLanguageOptOut" -Value 1

    Write-Step "Désactivation de la collecte d'activité (Timeline)..."
    Ensure-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0

    Write-Step "Désactivation du Wi-Fi Sense (partage auto de mots de passe)..."
    $wifiSensePath = "HKLM:\SOFTWARE\Microsoft\WcmSvc\wifinetworkmanager\config"
    Ensure-RegistryKey -Path $wifiSensePath
    Set-ItemProperty -Path $wifiSensePath -Name "AutoConnectAllowedOEM" -Value 0

    Write-Step "Désactivation de la cartographie d'activités Cortana..."
    Ensure-RegistryKey -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0

    Write-Step "Suppression des suggestions/publicités dans l'explorateur et le menu Démarrer..."
    Ensure-RegistryKey -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager"
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SoftLandingEnabled" -Value 0
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 0
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -Value 0
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353698Enabled" -Value 0

    Write-OK "Vie privée : OK"
}
