$ErrorActionPreference = "Stop"

Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Host "=== CONTENEDORES ===" -ForegroundColor Cyan
docker compose ps

Write-Host ""
Write-Host "=== SESIONES BGP EN R-TRANSIT ===" -ForegroundColor Cyan
docker exec bgp-r-transit vtysh -c "show ip bgp summary"

Write-Host ""
Write-Host "=== TABLA BGP EN R-CLIENTE ===" -ForegroundColor Cyan
docker exec bgp-r-cliente vtysh -c "show ip bgp"

Write-Host ""
Write-Host "=== ACCESO AL SERVIDOR ===" -ForegroundColor Cyan
docker exec bgp-cliente curl -s http://10.10.0.10