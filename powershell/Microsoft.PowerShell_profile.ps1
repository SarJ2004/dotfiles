Import-Module -Name Terminal-Icons
# Invoke-Expression (&starship init powershell)
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle ListView
Set-PSReadLineOption -EditMode Windows
function nfzf {
    $selected = fd . | fzf
    if ($selected) {
        $path = Resolve-Path $selected
        if (Test-Path $path -PathType Container) {
            Push-Location $path
            nvim .
            Pop-Location
        } elseif (Test-Path $path -PathTPype Leaf) {
            Push-Location (Split-Path $path -Parent)
            nvim $path
            Pop-Location
        }
    }
}

function vfzf {
    $selected = fd . | fzf
    if ($selected) {
        $path = Resolve-Path $selected
        if (Test-Path $path -PathType Container) {
            code -n $path          # Open as folder
        } elseif (Test-Path $path -PathType Leaf) {
            $dir = Split-Path $path -Parent
            code -n $dir --goto $path  # Open folder + jump to file
        }
    }
}


function efzf {
    $selected = fd . | fzf
    if ($selected) {
        $fullPath = Resolve-Path $selected
        if (Test-Path $fullPath -PathType Leaf) {
            # If it's a file, open the containing folder and highlight the file
            explorer.exe "/select,$fullPath"
        } else {
            # If it's a directory, open it
            explorer.exe "$fullPath"
        }
    }
}

function cdfzf {
    $dir = Get-ChildItem -Directory -Recurse | Select-Object -ExpandProperty FullName | fzf
    if ($dir) { Set-Location $dir }
}
oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\velvet.omp.json" | Invoke-Expression
