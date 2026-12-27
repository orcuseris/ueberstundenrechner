$ErrorActionPreference = 'Stop'
$web = Join-Path $PSScriptRoot 'web-source'

if (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) {
    throw 'pnpm is missing. Install Node.js LTS, then run: npm install -g pnpm@10.6.5'
}

Push-Location $web
try {
    pnpm install
    if ($LASTEXITCODE -ne 0) { throw 'pnpm install failed' }
    # Starts the dev server and opens the browser. Stop with Ctrl+C.
    pnpm exec vite --port 5173 --open
} finally {
    Pop-Location
}
