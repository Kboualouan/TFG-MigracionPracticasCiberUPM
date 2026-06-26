$ErrorActionPreference = "Stop"

Write-Host "Restaurando el laboratorio BGP..." -ForegroundColor Cyan

Set-Location (Split-Path -Parent $PSScriptRoot)

docker compose down
docker compose up -d --force-recreate

Write-Host "Esperando a que BGP converja..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

Write-Host ""
Write-Host "Estado de las sesiones BGP:" -ForegroundColor Cyan
docker exec bgp-r-transit vtysh -c "show ip bgp summary"

Write-Host ""
Write-Host "Comprobando el servidor legítimo:" -ForegroundColor Cyan
docker exec bgp-cliente curl -s http://10.10.0.10

Write-Host ""
Write-Host "Laboratorio restaurado." -ForegroundColor Green