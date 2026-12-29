# Packs Key Finder into dist\Key-Finder.zip. With -Publish it also puts the source and
# the release on GitHub, where the Slop Jamz dashboard offers it.
#   powershell -ExecutionPolicy Bypass -File release.ps1 -Version 1.0.0 -NotesFile notes.txt [-Publish]
param(
    [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version,
    [Parameter(Mandatory)][string]$NotesFile,
    [switch]$Publish
)
$ErrorActionPreference = 'Stop'
$NotesFile = (Resolve-Path -LiteralPath $NotesFile).Path
Set-Location -LiteralPath $PSScriptRoot
$env:PATH = "$env:ProgramFiles\GitHub CLI;$env:PATH"
if (git status --porcelain) { throw 'Commit the changes first, so the release matches the source.' }

New-Item -ItemType Directory -Force dist | Out-Null
$zip = "$PSScriptRoot\dist\Key-Finder.zip"
Compress-Archive -LiteralPath 'Key Finder.html' -DestinationPath $zip -Force
Write-Output "Packed $zip"

& "$PSScriptRoot\publish-source.ps1" -Message "Source of version $Version" -Publish:$Publish
if ($Publish) {
    gh release create "v$Version" $zip --repo Slop-Jamz/key-finder --title "Key Finder $Version" --notes-file $NotesFile --latest
    if ($LASTEXITCODE -ne 0) { throw 'Publishing failed' }
}
