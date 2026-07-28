#Requires -Version 5.1
$ErrorActionPreference = 'Stop'

function Ok   ($msg) { Write-Host "  OK  $msg" -ForegroundColor Green }
function Warn ($msg) { Write-Host "  !!  $msg" -ForegroundColor Yellow }
function Err  ($msg) { Write-Host "  XX  $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "==> __APP_NAME__ - setup" -ForegroundColor White
Write-Host ""

# -- uv --------------------------------------------------------------------------

if (Get-Command uv -ErrorAction SilentlyContinue) {
    Ok "uv $(uv --version)"
} else {
    Warn "uv not found. Installing..."
    Invoke-Expression (Invoke-RestMethod https://astral.sh/uv/install.ps1)

    $uvLocalBin = Join-Path $env:USERPROFILE '.local\bin'
    if (Test-Path $uvLocalBin) {
        $env:Path = "$uvLocalBin;$env:Path"
    }

    if (Get-Command uv -ErrorAction SilentlyContinue) {
        Ok "uv $(uv --version) installed."
        Warn "Restart your terminal so uv is available in new sessions."
    } else {
        Err "Could not install uv. Visit https://docs.astral.sh/uv/getting-started/installation/"
        exit 1
    }
}

# -- Python dependencies -----------------------------------------------------------

Write-Host ""
Write-Host "==> Installing dependencies..."
uv sync
if ($LASTEXITCODE -ne 0) {
    Err "uv sync failed."
    exit 1
}
Ok "Dependencies installed."

# -- Optional: frontend (Node.js / npm) --------------------------------------------
# Delete this block if __APP_NAME__ has no frontend/ directory.
#
# Write-Host ""
# if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
#     Err "Node.js not found. Install it from https://nodejs.org/ (v18+)"
#     Warn "Skipping frontend install."
# } else {
#     $nodeVersion = node -e "process.stdout.write(process.versions.node)"
#     $nodeMajor = [int]($nodeVersion -split '\.')[0]
#     if ($nodeMajor -lt 18) {
#         Err "Node.js $nodeVersion is too old. v18+ required."
#         Warn "Skipping frontend install."
#     } else {
#         Ok "Node.js $nodeVersion"
#         Write-Host ""
#         Write-Host "==> Installing frontend dependencies..."
#         npm install --prefix frontend
#         Ok "Frontend dependencies installed."
#     }
# }

# -- Summary -----------------------------------------------------------------------

Write-Host ""
Write-Host "==> Done. Next steps:"
Write-Host ""
Write-Host "    uv run cli --help          <- see available commands"
Write-Host "    uv run cli docs serve      <- serve docs locally"
Write-Host "    uv run cli test            <- run the test suite"
Write-Host ""
