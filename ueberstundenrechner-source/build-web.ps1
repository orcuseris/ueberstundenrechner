$ErrorActionPreference = 'Stop'
$web = Join-Path $PSScriptRoot 'web-source'
$dist = Join-Path $web 'dist'
$assets = Join-Path $PSScriptRoot 'app/src/main/assets'

if (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) {
    throw 'pnpm is missing. Install Node.js LTS, then run: npm install -g pnpm@10.6.5'
}

Push-Location $web
try {
    pnpm install
    if ($LASTEXITCODE -ne 0) { throw 'pnpm install failed' }
    pnpm run build
    if ($LASTEXITCODE -ne 0) { throw 'Web build failed' }
} finally {
    Pop-Location
}

# Replace the bundled web files only after a successful build.
if (Test-Path $assets) { Remove-Item -Recurse -Force $assets }
New-Item -ItemType Directory -Path $assets | Out-Null
Copy-Item -Path (Join-Path $dist '*') -Destination $assets -Recurse -Force
Write-Host 'Done. Now build the APK in Android Studio.' -ForegroundColor Green
