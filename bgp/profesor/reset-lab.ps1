$ErrorActionPreference = "Stop"

Write-Host "Restaurando el laboratorio BGP..." -ForegroundColor Cyan

Set-Location (Split-Path -Parent $PSScriptRoot)

docker compose down
docker compose up -d --force-recreate

Write-Host "Esperando a que BGP converja..." -ForegroundColor Yellow

$sesionLista = $false

for ($intento = 1; $intento -le 12; $intento++) {
    $estado = docker exec bgp-r-transit vtysh -c "show ip bgp summary" 2>$null

    if ($estado -match "10\.0\.12\.1.*\s+1\s+\d+\s+N/A") {
        $sesionLista = $true
        break
    }

    Start-Sleep -Seconds 5
}

if (-not $sesionLista) {
    Write-Host "La sesión con R-VÍCTIMA aún no ha convergido. Reintentando..." -ForegroundColor Yellow
    docker exec bgp-r-victima vtysh -c "clear ip bgp 10.0.12.2"
    Start-Sleep -Seconds 5
}

Write-Host ""
Write-Host "Estado de las sesiones BGP:" -ForegroundColor Cyan
docker exec bgp-r-transit vtysh -c "show ip bgp summary"

Write-Host ""
Write-Host "Comprobando el servidor legítimo:" -ForegroundColor Cyan
docker exec bgp-cliente curl -s http://10.10.0.10

Write-Host ""
Write-Host "Laboratorio restaurado." -ForegroundColor Green