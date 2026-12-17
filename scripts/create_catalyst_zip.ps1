param (
    [string]$OutputDir = "."
)

$ErrorActionPreference = "Stop"
$ServerDir = Join-Path $PSScriptRoot "..\server"
$ZipName = "medidose-backend-catalyst.zip"
$ZipPath = Join-Path $OutputDir $ZipName

if (Test-Path $ZipPath) {
    Remove-Item $ZipPath -Force
}

$TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $TempDir | Out-Null

try {
    $Items = @(
        "index.js",
        "package.json",
        "package-lock.json",
        "app-config.json",
        "routes",
        "controllers",
        "middleware",
        "models",
        "config",
        "utils"
    )

    foreach ($item in $Items) {
        $source = Join-Path $ServerDir $item
        if (Test-Path $source) {
            Copy-Item -Path $source -Destination (Join-Path $TempDir $item) -Recurse -Force
        }
    }

    Compress-Archive -Path (Join-Path $TempDir "*") -DestinationPath $ZipPath -Force
    Write-Host "Created backend ZIP successfully at: $ZipPath"
}
finally {
    if (Test-Path $TempDir) {
        Remove-Item $TempDir -Recurse -Force
    }
}
