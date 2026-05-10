# ============================================================================
#  OptimizePC.ps1 — Point d'entrée avec menu de sélection
#  Auteur  : adapté pour usage personnel
#  Version : 2.3
#  Usage   : Lancer en tant qu'Administrateur dans PowerShell
# ============================================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "SilentlyContinue"
$scriptRoot = $PSScriptRoot
$moduleRoot = Join-Path $scriptRoot "modules"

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

function Import-OptimizeModules {
    $moduleFiles = @(
        "common.ps1",
        "privacy.ps1",
        "services.ps1",
        "performance.ps1",
        "ui.ps1",
        "network.ps1",
        "bloatware.ps1",
        "system.ps1",
        "wsl.ps1"
    )

    foreach ($moduleFile in $moduleFiles) {
        . (Join-Path $moduleRoot $moduleFile)
    }
}

function Show-OptimizeBanner {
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
                Optimisation PC — Windows 10 / 11         v2.3
"@ -ForegroundColor Cyan
}

function Show-OptimizeTui {
    param(
        [int[]]$SelectedIds,
        [int]$CursorIndex
    )

    $modules = @(
        @{ Id = 1; Name = "Privacy";     Description = "Télémétrie, tracking, suggestions" },
        @{ Id = 2; Name = "Services";    Description = "Services Windows non essentiels" },
        @{ Id = 3; Name = "Performance"; Description = "Plan d'alimentation et CPU" },
        @{ Id = 4; Name = "UI";          Description = "Interface, animations, menu Win11" },
        @{ Id = 5; Name = "Réseau";      Description = "Ethernet, latence, QoS" },
        @{ Id = 6; Name = "Bloatware";   Description = "Suppression des apps préinstallées" },
        @{ Id = 7; Name = "Système";     Description = "Registry, GameDVR, nettoyage" },
        @{ Id = 8; Name = "WSL";         Description = "Activation du sous-système Linux" }
    )

    Clear-Host
    Show-OptimizeBanner
    Write-Section "Menu TUI"
    Write-Host "  Navigation : ↑ ↓ ou J/K | Espace = cocher/décocher | Entrée = lancer | A = tout | Q = quitter" -ForegroundColor DarkGray
    Write-Host ""

    foreach ($module in $modules) {
        $isSelected = $SelectedIds -contains $module.Id
        $pointer = if ($CursorIndex -eq ($module.Id - 1)) { ">" } else { " " }
        $check = if ($isSelected) { "[x]" } else { "[ ]" }
        $line = "  $pointer $check $($module.Id). $($module.Name) - $($module.Description)"

        if ($CursorIndex -eq ($module.Id - 1)) {
            Write-Host $line -ForegroundColor Black -BackgroundColor DarkCyan
        } elseif ($isSelected) {
            Write-Host $line -ForegroundColor Green
        } else {
            Write-Host $line -ForegroundColor White
        }
    }

    Write-Host ""
    Write-Host "  Modules cochés : $($SelectedIds.Count) / 8" -ForegroundColor Cyan
}

function Get-OptimizeSelection {
    $selectedIds = New-Object 'System.Collections.Generic.HashSet[int]'
    $cursorIndex = 0
    $maxIndex = 7
    $rawUi = $Host.UI.RawUI
    $oldCursorVisible = $rawUi.CursorVisible

    try {
        $rawUi.CursorVisible = $false

        while ($true) {
            Show-OptimizeTui -SelectedIds @($selectedIds) -CursorIndex $cursorIndex
            $key = $rawUi.ReadKey('NoEcho,IncludeKeyDown')

            switch ($key.VirtualKeyCode) {
                38 { if ($cursorIndex -gt 0) { $cursorIndex-- } }
                40 { if ($cursorIndex -lt $maxIndex) { $cursorIndex++ } }
                37 { if ($cursorIndex -gt 0) { $cursorIndex-- } }
                39 { if ($cursorIndex -lt $maxIndex) { $cursorIndex++ } }
                74 { if ($cursorIndex -gt 0) { $cursorIndex-- } } # J
                75 { if ($cursorIndex -lt $maxIndex) { $cursorIndex++ } } # K
                32 {
                    $id = $cursorIndex + 1
                    if ($selectedIds.Contains($id)) {
                        [void]$selectedIds.Remove($id)
                    } else {
                        [void]$selectedIds.Add($id)
                    }
                }
                65 {
                    if ($key.Character -eq 'a' -or $key.Character -eq 'A') {
                        if ($selectedIds.Count -eq 8) {
                            $selectedIds.Clear()
                        } else {
                            $selectedIds.Clear()
                            1..8 | ForEach-Object { [void]$selectedIds.Add($_) }
                        }
                    }
                }
                13 {
                    if ($selectedIds.Count -eq 0) {
                        1..8 | ForEach-Object { [void]$selectedIds.Add($_) }
                    }
                    return @(1..8 | Where-Object { $selectedIds.Contains($_) })
                }
                81 {
                    if ($key.Character -eq 'q' -or $key.Character -eq 'Q') {
                        return @()
                    }
                }
            }
        }
    } finally {
        $rawUi.CursorVisible = $oldCursorVisible
    }
}

function Invoke-SelectedModules {
    param([int[]]$ModuleIds)

    $modules = @(
        @{ Id = 1; Name = "Privacy";     Action = { Invoke-OptimizePrivacy } },
        @{ Id = 2; Name = "Services";    Action = { Invoke-OptimizeServices } },
        @{ Id = 3; Name = "Performance"; Action = { Invoke-OptimizePerformance } },
        @{ Id = 4; Name = "UI";          Action = { Invoke-OptimizeUI } },
        @{ Id = 5; Name = "Réseau";      Action = { Invoke-OptimizeNetwork } },
        @{ Id = 6; Name = "Bloatware";   Action = { Invoke-RemoveBloatware } },
        @{ Id = 7; Name = "Système";     Action = { Invoke-OptimizeSystem } },
        @{ Id = 8; Name = "WSL";         Action = { Invoke-OptimizeWSL } }
    )

    $selectedModules = foreach ($id in $ModuleIds) {
        $modules | Where-Object { $_.Id -eq $id }
    }

    $bloatwareResult = $null

    foreach ($module in $selectedModules) {
        $result = & $module.Action
        if ($module.Id -eq 6) {
            $bloatwareResult = $result
        }
    }

    return [pscustomobject]@{
        SelectedModules = $selectedModules
        BloatwareResult  = $bloatwareResult
    }
}

Import-OptimizeModules
Show-OptimizeBanner

$moduleIds = Get-OptimizeSelection
if ($moduleIds.Count -eq 0) {
    Write-Host "  Quitter sans exécuter de module." -ForegroundColor DarkYellow
    return
}

$execution = Invoke-SelectedModules -ModuleIds $moduleIds

Write-Host ""
Write-Host "══════════════════════════════════════════════" -ForegroundColor Green
Write-Host "  OPTIMISATION TERMINÉE AVEC SUCCÈS !" -ForegroundColor Green
Write-Host "══════════════════════════════════════════════" -ForegroundColor Green
Write-Host ""
Write-Host "  Modules exécutés :" -ForegroundColor White
foreach ($module in $execution.SelectedModules) {
    Write-Host "  ✔ $($module.Name)" -ForegroundColor Green
}
if ($execution.BloatwareResult) {
    Write-Host "  ✔ Bloatware supprimé ($($execution.BloatwareResult.Removed) apps)" -ForegroundColor Green
}
Write-Host ""
Write-Host "  ⚠  Un REDÉMARRAGE est nécessaire pour appliquer tous les changements." -ForegroundColor Yellow
Write-Host ""

$restart = Read-Host "  Voulez-vous redémarrer maintenant ? (O/N)"
if ($restart -eq "O" -or $restart -eq "o") {
    Write-Host "  Redémarrage dans 5 secondes..." -ForegroundColor Cyan
    Start-Sleep -Seconds 5
    Restart-Computer -Force
}
