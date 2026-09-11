$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$distPath = Join-Path $projectRoot 'dist'
New-Item -ItemType Directory -Force -Path $distPath | Out-Null

Push-Location $projectRoot
try {
    nim c -d:release --app:gui --path:src -o:dist/nim_wifi_toolkit.exe src/nim_wifi_toolkit.nim
    if ($LASTEXITCODE -ne 0) { throw 'Nim release build failed.' }

    $opensslRoots = @(
        'C:\Program Files\Git\mingw64\bin',
        'C:\Program Files\OpenSSL-Win64\bin'
    )
    foreach ($root in $opensslRoots) {
        if (Test-Path -LiteralPath $root) {
            foreach ($name in @('libssl-3-x64.dll', 'libcrypto-3-x64.dll')) {
                $source = Join-Path $root $name
                if (Test-Path -LiteralPath $source) {
                    Copy-Item -LiteralPath $source -Destination $distPath -Force
                }
            }
            break
        }
    }
    Copy-Item -LiteralPath (Join-Path $projectRoot 'LICENSE') -Destination $distPath -Force
    Write-Host "Release created in $distPath"
} finally {
    Pop-Location
}
