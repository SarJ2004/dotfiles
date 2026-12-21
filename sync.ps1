<#
.SYNOPSIS
  Pull remote changes, then commit and push any local edits.
  Because configs are symlinked into this repo, editing them anywhere edits the repo.
#>
param([string]$Message = "sync: $(hostname) $(Get-Date -Format 'yyyy-MM-dd HH:mm')")

$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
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
