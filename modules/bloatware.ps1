function Invoke-RemoveBloatware {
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
            $removed++
        } else {
            $notFound++
        }

        Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like $AppName } |
            Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
    }

    Write-OK "$removed application(s) supprimée(s). ($notFound déjà absentes)"

    return [pscustomobject]@{
        Removed  = $removed
        NotFound = $notFound
    }
}
