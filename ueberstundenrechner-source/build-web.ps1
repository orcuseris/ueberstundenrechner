$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$webRoot = Join-Path $projectRoot 'web-source'
$dist = Join-Path $webRoot 'artifacts/overtime-calculator/dist/public'
$androidAssets = Join-Path $projectRoot 'app/src/main/assets'

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    throw 'Node.js is missing. Install the current Node.js LTS version, then run this script again.'
}
if (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) {
    throw 'pnpm is missing. Run npm install -g pnpm@10.6.5'
}

Push-Location $webRoot
try {
    Write-Host 'Installing the original Replit source dependencies...' -ForegroundColor Cyan
    pnpm install --frozen-lockfile

    $env:BASE_PATH = '/'
    $env:PORT = '4173'
    $env:NODE_ENV = 'production'

    Write-Host 'Building the original React/TypeScript frontend...' -ForegroundColor Cyan
    pnpm --filter '@workspace/overtime-calculator' run build
} finally {
    Pop-Location
}

if (-not (Test-Path (Join-Path $dist 'index.html'))) {
    throw "Frontend build did not produce index.html at: $dist"
}

# Only replace bundled web assets after a successful frontend build.
if (Test-Path $androidAssets) {
    Get-ChildItem -LiteralPath $androidAssets -Force | Remove-Item -Recurse -Force
} else {
    New-Item -ItemType Directory -Path $androidAssets -Force | Out-Null
}
Copy-Item -Path (Join-Path $dist '*') -Destination $androidAssets -Recurse -Force

Write-Host ''
Write-Host 'Done. Original React frontend copied into Android assets.' -ForegroundColor Green
Write-Host 'Now open this project in Android Studio and choose Build > Build Bundle(s) / APK(s) > Build APK(s).' -ForegroundColor Green

