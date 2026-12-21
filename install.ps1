<#
.SYNOPSIS
  Symlinks every config in this repo to where its app expects it.
  Existing real files are moved aside to <name>.bak-<timestamp> (never deleted).
  Re-running is safe: links that already point here are skipped.

  Needs Windows Developer Mode (or an admin shell) for symlinks.

.EXAMPLE
  ./install.ps1 -WhatIf   # preview, change nothing
  ./install.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
$Repo = $PSScriptRoot

# repo path  ->  live location
$Links = [ordered]@{
  'vscode\settings.json'                               = "$env:APPDATA\Code\User\settings.json"
  'vscode\keybindings.json'                            = "$env:APPDATA\Code\User\keybindings.json"
  'vscode\snippets'                                    = "$env:APPDATA\Code\User\snippets"
  'nvim'                                               = "$env:LOCALAPPDATA\nvim"
  'powershell\Microsoft.PowerShell_profile.ps1'        = "$HOME\Documents\PowerShell\Microsoft.PowerShell_profile.ps1"
  'powershell\powershell.config.json'                  = "$HOME\Documents\PowerShell\powershell.config.json"
  'windows-powershell\Microsoft.PowerShell_profile.ps1'= "$HOME\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1"
  'windows-terminal\settings.json'                     = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
  'starship\starship.toml'                             = "$HOME\.config\starship.toml"
  'git\.gitconfig'                                     = "$HOME\.gitconfig"
  'git\ignore'                                         = "$HOME\.config\git\ignore"
  'komorebi\komorebi.json'                             = "$HOME\komorebi.json"
  'komorebi\komorebi.bar.json'                         = "$HOME\komorebi.bar.json"
  'komorebi\applications.json'                         = "$HOME\applications.json"
  'komorebi\whkdrc'                                    = "$HOME\.config\whkdrc"
  'yasb\config.yaml'                                   = "$HOME\.config\yasb\config.yaml"
  'yasb\styles.css'                                    = "$HOME\.config\yasb\styles.css"
  'cava'                                               = "$HOME\.config\cava"
  'winfetch\config.ps1'                                = "$HOME\.config\winfetch\config.ps1"
}

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'

foreach ($rel in $Links.Keys) {
  $src    = Join-Path $Repo $rel
  $target = $Links[$rel]

  if (-not (Test-Path $src)) { Write-Warning "missing in repo: $rel"; continue }

  $item = Get-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
  if ($item -and $item.LinkType -eq 'SymbolicLink' -and $item.Target -eq $src) {
    Write-Host "ok      $target" -ForegroundColor DarkGray
    continue
  }

  $parent = Split-Path $target
  if (-not (Test-Path $parent) -and $PSCmdlet.ShouldProcess($parent, 'create directory')) {
    New-Item -ItemType Directory -Force $parent | Out-Null
  }

  if ($item) {
    $backup = "$target.bak-$stamp"
    if ($PSCmdlet.ShouldProcess($target, "move to $backup")) {
      Move-Item -LiteralPath $target $backup
      Write-Host "backup  $backup" -ForegroundColor Yellow
    }
  }

  if ($PSCmdlet.ShouldProcess($target, "symlink -> $src")) {
    New-Item -ItemType SymbolicLink -Path $target -Target $src | Out-Null
    Write-Host "linked  $target" -ForegroundColor Green
  }
}

# Machine-local bits that are deliberately NOT in the repo
$local = "$HOME\.gitconfig.local"
if (-not (Test-Path $local)) {
  Write-Host "`nnote: put machine-specific git settings (e.g. [https] proxy) in $local" -ForegroundColor Cyan
}
if (-not $env:YASB_WEATHER_API_KEY -and -not [Environment]::GetEnvironmentVariable('YASB_WEATHER_API_KEY','User')) {
  Write-Host "note: set the yasb weather key with:" -ForegroundColor Cyan
  Write-Host "  [Environment]::SetEnvironmentVariable('YASB_WEATHER_API_KEY','<key>','User')" -ForegroundColor Cyan
}
