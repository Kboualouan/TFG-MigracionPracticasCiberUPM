Write-Host "=== Parando configuracion IPsec/AH/ESP ==="

$stack = "ipseclab"

function Get-ContainerIdByServiceName {
    param([string]$service)

    $container = docker ps --format "{{.ID}} {{.Names}}" | Select-String "${stack}_${service}\."
    if (-not $container) {
        throw "No se ha encontrado contenedor para el servicio $service"
    }

    return ($container.ToString().Split(" ")[0])
}

$HX_ID = Get-ContainerIdByServiceName "hx"
$SX_ID = Get-ContainerIdByServiceName "sx"

Write-Host "HX = $HX_ID"
Write-Host "SX = $SX_ID"

Write-Host "`n[1] Parando strongSwan si estuviera activo..."
docker exec $HX_ID /bin/sh -c "ipsec down lab 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ipsec down lab 2>/dev/null || true"
docker exec $HX_ID /bin/sh -c "ipsec stop 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ipsec stop 2>/dev/null || true"

Write-Host "`n[2] Limpiando politicas y estados XFRM..."
docker exec $HX_ID /bin/sh -c "ip xfrm state flush 2>/dev/null || true"
docker exec $HX_ID /bin/sh -c "ip xfrm policy flush 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ip xfrm state flush 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ip xfrm policy flush 2>/dev/null || true"

Write-Host "`n[3] Estado final en HX:"
docker exec $HX_ID /bin/sh -c "ip xfrm state list; ip xfrm policy list"

Write-Host "`n[4] Estado final en SX:"
docker exec $SX_ID /bin/sh -c "ip xfrm state list; ip xfrm policy list"

Write-Host "`n=== IPsec/AH/ESP limpiado ==="