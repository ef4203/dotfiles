#Requires -RunAsAdministrator

# Symlink the VSCode settings into the persist folder of a scoop installation

$ErrorActionPreference = "Stop"

$source = (Resolve-Path "$PSScriptRoot\..\Code\settings.json").Path
$scoopRoot = if ($env:SCOOP) { $env:SCOOP } else { "$HOME\scoop" }
$userDir = "$scoopRoot\persist\vscode\data\user-data\User"
$target = "$userDir\settings.json"

New-Item -ItemType Directory -Force $userDir | Out-Null

$existing = Get-Item $target -Force -ErrorAction SilentlyContinue
If ($existing)
{
    If ($existing.LinkType -eq "SymbolicLink" -and $existing.Target -contains $source)
    {
        Write-Host "Already linked: $target -> $source"
        return
    }

    # Discard whatever was there before
    Remove-Item $target -Force
}

New-Item -ItemType SymbolicLink -Path $target -Target $source | Out-Null
Write-Host "Linked: $target -> $source"
