function Invoke-OptimizeNetwork {
    Write-Section "5/8 · RÉSEAU — Optimisation Ethernet / Latence"

    Write-Step "Désactivation de la limite de bande passante réservée à Windows (20% libérés)..."
    $qosPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched"
    Ensure-RegistryKey -Path $qosPath
    Set-ItemProperty -Path $qosPath -Name "NonBestEffortLimit" -Value 0

    Write-Step "Optimisation TCP/IP (Nagle désactivé pour latence gaming)..."
    $tcpPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    if (Test-Path $tcpPath) {
        Get-ChildItem -Path $tcpPath | ForEach-Object {
            Set-ItemProperty -Path $_.PSPath -Name "TcpAckFrequency" -Value 1 -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $_.PSPath -Name "TCPNoDelay" -Value 1 -ErrorAction SilentlyContinue
        }
    }

    Write-Step "Activation du DNS cache optimisé..."
    Set-Service -Name "Dnscache" -StartupType Automatic
    Start-Service -Name "Dnscache" -ErrorAction SilentlyContinue

    Write-Step "Désactivation de la limitation QoS générique..."
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" -Name "DisableTaskOffload" -Value 0

    Write-OK "Réseau : OK"
}
