$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$webRoot = Join-Path $root 'web-source'
$packageJson = Join-Path $webRoot 'package.json'
$workspaceYaml = Join-Path $webRoot 'pnpm-workspace.yaml'
$buildScript = Join-Path $root 'build-web.ps1'

foreach ($path in @($packageJson, $workspaceYaml, $buildScript)) {
    if (-not (Test-Path -LiteralPath $path)) {
        throw "Could not find $path. Put this script in the Android project root, next to build-web.ps1."
    }
}

# Replit's preinstall hook invokes POSIX `sh`, which is not present in a standard Windows shell.
$packageText = Get-Content -LiteralPath $packageJson -Raw
$packageText = [regex]::Replace($packageText, '(?m)^\s*"preinstall"\s*:\s*"sh -c .*",\r?\n', '')
Set-Content -LiteralPath $packageJson -Value $packageText -Encoding UTF8

# The exported Replit workspace explicitly excluded Windows x64 native packages.
# Restore the native packages required by Rollup, esbuild, Lightning CSS and Tailwind on Windows x64.
$yamlText = Get-Content -LiteralPath $workspaceYaml -Raw
$patterns = @(
    '(?m)^\s*"esbuild>@esbuild/win32-x64": "-",?\r?\n',
    '(?m)^\s*"lightningcss>lightningcss-win32-x64-msvc": "-",?\r?\n',
    '(?m)^\s*"@tailwindcss/oxide>@tailwindcss/oxide-win32-x64-msvc": "-",?\r?\n',
    '(?m)^\s*"rollup>@rollup/rollup-win32-x64-msvc": "-",?\r?\n'
)
foreach ($pattern in $patterns) { $yamlText = [regex]::Replace($yamlText, $pattern, '') }
Set-Content -LiteralPath $workspaceYaml -Value $yamlText -Encoding UTF8

# Make build-web.ps1 use the installed pnpm command directly (not Corepack).
$buildText = Get-Content -LiteralPath $buildScript -Raw
$buildText = [regex]::Replace(
    $buildText,
    '(?s)if \(-not \(Get-Command corepack -ErrorAction SilentlyContinue\)\) \{.*?\}\s*',
    "if (-not (Get-Command pnpm -ErrorAction SilentlyContinue)) {`r`n    throw 'pnpm is missing. Run npm install -g pnpm@10.6.5'`r`n}`r`n"
)
$buildText = $buildText.Replace('corepack pnpm', 'pnpm')
Set-Content -LiteralPath $buildScript -Value $buildText -Encoding UTF8

Write-Host 'Windows build configuration patched.' -ForegroundColor Green
Write-Host 'Next, run these commands from this project root:' -ForegroundColor Cyan
Write-Host '  Remove-Item -Recurse -Force .\web-source\node_modules -ErrorAction SilentlyContinue'
Write-Host '  cd .\web-source'
Write-Host '  pnpm install --no-frozen-lockfile --force'
Write-Host '  cd ..'
Write-Host '  .\build-web.ps1'
