function Ensure-RegistryKey {
    param([string]$Path)

    if (!(Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
}
