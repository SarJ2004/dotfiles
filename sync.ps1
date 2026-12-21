<#
.SYNOPSIS
  Snapshot VS Code settings into the repo, then commit, pull --rebase, and push.
  Other configs are symlinked into this repo, so their edits are already here.
  VS Code is owned by its built-in Settings Sync; this is a one-way copy for the record.
#>
param([string]$Message = "sync: $(hostname) $(Get-Date -Format 'yyyy-MM-dd HH:mm')")

$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
  # one-way snapshot: VS Code -> repo
  $code = "$env:APPDATA\Code\User"
  New-Item -ItemType Directory -Force vscode | Out-Null
  foreach ($f in 'settings.json','keybindings.json') {
    if (Test-Path "$code\$f") { Copy-Item "$code\$f" "vscode\$f" -Force }
  }
  if (Test-Path "$code\snippets") {
    Remove-Item -Recurse -Force vscode\snippets -ErrorAction SilentlyContinue
    Copy-Item -Recurse "$code\snippets" vscode\snippets
  }
  if (Get-Command code -ErrorAction SilentlyContinue) {
    code --list-extensions | Set-Content vscode\extensions.txt
  }

  git add -A
  if (git status --porcelain) { git commit -q -m $Message; Write-Host "committed: $Message" }
  if (git remote) {
    git pull --rebase -q
    git push -q
    Write-Host "pushed."
  } else {
    Write-Host "no remote configured; committed locally only."
  }
} finally { Pop-Location }
