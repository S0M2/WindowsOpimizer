function Invoke-OptimizeWSL {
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
}
