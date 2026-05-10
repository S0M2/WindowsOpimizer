function Invoke-OptimizePerformance {
    Write-Section "3/8 · PERFORMANCE — Plan d'alimentation et CPU"

    Write-Step "Activation du plan Haute Performance..."
    powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c

    Write-Step "Tentative d'activation du plan Performances Ultimes (Windows 10/11)..."
    $ultimateOutput = powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 2>&1 | Out-String
    if ($ultimateOutput -match '([0-9A-Fa-f-]{36})') {
        $guid = $Matches[1]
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
}
