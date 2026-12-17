<#
  ConsoleMode.ps1 - boot Windows straight into Playnite Fullscreen (Steam Deck-style).

  Usage (run from a normal, non-admin PowerShell as the gaming user):
    .\ConsoleMode.ps1 -Mode Install    # boot into Playnite from now on + create "Return to Game Mode" shortcut
    .\ConsoleMode.ps1 -Mode Desktop    # leave Game Mode: start the normal Windows desktop
    .\ConsoleMode.ps1 -Mode Game       # leave the desktop: back to Playnite Fullscreen
    .\ConsoleMode.ps1 -Mode Uninstall  # undo everything, boot into the normal desktop again

  Only touches the CURRENT USER's shell setting (HKCU), so other accounts are unaffected.
  Escape hatch if anything goes wrong: Ctrl+Alt+Del > Task Manager > Run new task > explorer.exe
#>
param(
    [Parameter(Mandatory)]
    [ValidateSet('Install', 'Desktop', 'Game', 'Uninstall')]
    [string]$Mode
)

$ErrorActionPreference = 'Stop'
$WinlogonKey = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Winlogon'
$ScriptPath  = $MyInvocation.MyCommand.Path

function Get-PlayniteFullscreen {
    $candidates = @(
        "$env:LOCALAPPDATA\Playnite\Playnite.FullscreenApp.exe",
        "$env:ProgramFiles\Playnite\Playnite.FullscreenApp.exe",
        "${env:ProgramFiles(x86)}\Playnite\Playnite.FullscreenApp.exe"
    )
    $found = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $found) { throw "Couldn't find Playnite.FullscreenApp.exe. Install Playnite first, or edit the paths in Get-PlayniteFullscreen." }
    return $found
}

function Set-Shell([string]$Value) {
    if (-not (Test-Path $WinlogonKey)) { New-Item -Path $WinlogonKey -Force | Out-Null }
    Set-ItemProperty -Path $WinlogonKey -Name Shell -Value $Value
}

switch ($Mode) {

    'Install' {
        $playnite = Get-PlayniteFullscreen
        Set-Shell "`"$playnite`""

        # Desktop shortcut so you can get back to Game Mode from the Windows desktop
        $shell = New-Object -ComObject WScript.Shell
        $lnk = $shell.CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\Return to Game Mode.lnk")
        $lnk.TargetPath   = 'powershell.exe'
        $lnk.Arguments    = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`" -Mode Game"
        $lnk.IconLocation = $playnite
        $lnk.Save()

        Write-Host "Done. Next sign-in boots into Playnite Fullscreen."
        Write-Host ""
        Write-Host "Add the 'Desktop Mode' button in Playnite (Desktop view > Add Game > Manually):"
        Write-Host "  Name:      Desktop Mode"
        Write-Host "  Play action > Type: File"
        Write-Host "  Path:      powershell.exe"
        Write-Host "  Arguments: -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$ScriptPath`" -Mode Desktop"
    }

    'Desktop' {
        # Explorer only builds the taskbar/desktop if it believes it is the shell,
        # so flip the setting briefly, start it, then flip it back.
        $playnite = Get-PlayniteFullscreen
        Set-Shell 'explorer.exe'
        Start-Process explorer.exe
        Start-Sleep -Seconds 5
        Set-Shell "`"$playnite`""

        Get-Process -Name 'Playnite.FullscreenApp' -ErrorAction SilentlyContinue | Stop-Process -Force
    }

    'Game' {
        $playnite = Get-PlayniteFullscreen
        Start-Process $playnite
        Start-Sleep -Seconds 3
        Get-Process -Name explorer -ErrorAction SilentlyContinue | Stop-Process -Force
    }

    'Uninstall' {
        Remove-ItemProperty -Path $WinlogonKey -Name Shell -ErrorAction SilentlyContinue
        Remove-Item "$([Environment]::GetFolderPath('Desktop'))\Return to Game Mode.lnk" -ErrorAction SilentlyContinue
        Write-Host "Reverted. Next sign-in boots into the normal Windows desktop."
    }
}
