$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImagesDir = Join-Path $RootDir "common-images"

Write-Host "=== Construcción de imágenes comunes TLS/IPsec ==="

Write-Host "`n[1/4] Construyendo tfg-hx..."
docker build -t tfg-hx:latest (Join-Path $ImagesDir "hx")
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo construir la imagen tfg-hx."
}

Write-Host "`n[2/4] Construyendo tfg-kx..."
docker build -t tfg-kx:latest (Join-Path $ImagesDir "kx")
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo construir la imagen tfg-kx."
}

Write-Host "`n[3/4] Construyendo tfg-rx..."
docker build -t tfg-rx:latest (Join-Path $ImagesDir "rx")
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo construir la imagen tfg-rx."
}

Write-Host "`n[4/4] Construyendo tfg-sx..."
docker build -t tfg-sx:latest (Join-Path $ImagesDir "sx")
if ($LASTEXITCODE -ne 0) {
    throw "No se pudo construir la imagen tfg-sx."
}

Write-Host "`n=== Imágenes construidas correctamente ==="
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}" |
    Select-String "tfg-hx|tfg-kx|tfg-rx|tfg-sx|REPOSITORY"