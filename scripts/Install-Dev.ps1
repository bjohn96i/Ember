<#
  Install-Dev.ps1 - copy the Ember theme into Playnite for testing.
  Run from the repo root:  .\scripts\Install-Dev.ps1
  Close Playnite first; restart it afterwards to load changes.
#>
$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot '..\theme'
$target = Join-Path $env:APPDATA 'Playnite\Themes\Fullscreen\Ember'

if (Get-Process -Name 'Playnite.FullscreenApp', 'Playnite.DesktopApp' -ErrorAction SilentlyContinue) {
    Write-Warning 'Playnite is running. Close it first so the theme files are not locked.'
    return
}

if (Test-Path $target) { Remove-Item $target -Recurse -Force }
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -Path (Join-Path $source '*') -Destination $target -Recurse -Force
Write-Host "Ember installed to $target"
Write-Host 'Start Playnite, then Settings > Fullscreen > Theme > Ember.'
