param(
    [switch]$Debug
)

$ErrorActionPreference = 'Stop'
$cargo = Get-Command cargo -ErrorAction SilentlyContinue
if (-not $cargo) {
    throw 'Rust is not installed. Install rustup and the Microsoft C++ Build Tools, then run this script again.'
}

$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
Push-Location $root
try {
    $arguments = @('build', '--locked', '--package', 'velora')
    if (-not $Debug) {
        $arguments += '--release'
    }
    & $cargo.Source @arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Velora build failed with exit code $LASTEXITCODE"
    }

    $profile = if ($Debug) { 'debug' } else { 'release' }
    Write-Output (Join-Path $root "target\$profile\velora.exe")
}
finally {
    Pop-Location
}
