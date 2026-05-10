function Invoke-OptimizeServices {
    Write-Section "2/8 · SERVICES — Désactivation des services non essentiels"

    $ServicesToDisable = @(
        @{ Name = "DiagTrack";        Label = "Télémétrie connectée (DiagTrack)" },
        @{ Name = "dmwappushservice"; Label = "Routage WAP Push" },
        @{ Name = "SysMain";          Label = "SuperFetch/SysMain (inutile sur SSD)" },
        @{ Name = "WSearch";          Label = "Windows Search (indexation — à désactiver si SSD rapide)" },
        @{ Name = "Fax";              Label = "Service Fax" },
        @{ Name = "MapsBroker";       Label = "Téléchargement de cartes hors-ligne" },
        @{ Name = "RetailDemo";       Label = "Mode démo retail" },
        @{ Name = "RemoteRegistry";   Label = "Registre distant (sécurité)" },
        @{ Name = "XblAuthManager";   Label = "Xbox Live Auth Manager" },
        @{ Name = "XblGameSave";      Label = "Xbox Live Game Save" },
        @{ Name = "XboxNetApiSvc";    Label = "Xbox Network API" },
        @{ Name = "XboxGipSvc";       Label = "Xbox Accessory Management" }
    )

    foreach ($svc in $ServicesToDisable) {
        Write-Step "Désactivation : $($svc.Label)..."
        Stop-Service -Name $svc.Name -Force -ErrorAction SilentlyContinue
        Set-Service -Name $svc.Name -StartupType Disabled -ErrorAction SilentlyContinue
    }

    Write-Step "Désactivation de la mise à jour automatique des drivers (évite les conflits GPU)..."
    Ensure-RegistryKey -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching"
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching" -Name "SearchOrderConfig" -Value 0

    Write-OK "Services : OK"
}
