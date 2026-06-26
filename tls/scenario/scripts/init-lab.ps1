Write-Host "=== Inicializando laboratorio TLS/IPSec Docker Swarm ==="

$stack = "tlslab"
$redAName = "${stack}_red_a"
$redBName = "${stack}_red_b"

function Get-ContainerIdByServiceName {
    param(
        [string]$service
    )

    $container = docker ps --format "{{.ID}} {{.Names}}" | Select-String "${stack}_${service}\."
    if (-not $container) {
        throw "No se ha encontrado contenedor para el servicio $service"
    }

    return ($container.ToString().Split(" ")[0])
}

function Get-IPFromNetwork {
    param(
        [string]$networkName,
        [string]$service
    )

    $network = docker network inspect $networkName | ConvertFrom-Json

    foreach ($prop in $network.Containers.PSObject.Properties) {
        $containerName = $prop.Value.Name
        if ($containerName -like "${stack}_${service}.*") {
            return ($prop.Value.IPv4Address.Split("/")[0])
        }
    }

    throw "No se ha encontrado IP para $service en $networkName"
}

Write-Host "`n[1] Obteniendo contenedores..."

$HX_ID = Get-ContainerIdByServiceName "hx"
$KX_ID = Get-ContainerIdByServiceName "kx"
$RX_ID = Get-ContainerIdByServiceName "rx"
$SX_ID = Get-ContainerIdByServiceName "sx"

Write-Host "HX = $HX_ID"
Write-Host "KX = $KX_ID"
Write-Host "RX = $RX_ID"
Write-Host "SX = $SX_ID"

Write-Host "`n[2] Obteniendo IPs actuales..."

$HX_IP = Get-IPFromNetwork $redAName "hx"
$KX_IP = Get-IPFromNetwork $redAName "kx"
$RX_A_IP = Get-IPFromNetwork $redAName "rx"
$RX_B_IP = Get-IPFromNetwork $redBName "rx"
$SX_IP = Get-IPFromNetwork $redBName "sx"

Write-Host "HX_IP   = $HX_IP"
Write-Host "KX_IP   = $KX_IP"
Write-Host "RX_A_IP = $RX_A_IP"
Write-Host "RX_B_IP = $RX_B_IP"
Write-Host "SX_IP   = $SX_IP"

Write-Host "`n[3] Configurando HX..."

docker exec $HX_ID /bin/sh -c "ip route del $SX_IP/32 2>/dev/null || true"
docker exec $HX_ID /bin/sh -c "ip route add $SX_IP/32 via $KX_IP"
docker exec $HX_ID /bin/sh -c "grep -v 'www.practicamucs.com' /etc/hosts > /tmp/hosts && cat /tmp/hosts > /etc/hosts && echo '$SX_IP www.practicamucs.com' >> /etc/hosts"

Write-Host "`n[4] Configurando KX..."

docker exec $KX_ID /bin/sh -c "ip route del $SX_IP/32 2>/dev/null || true"
docker exec $KX_ID /bin/sh -c "ip route add $SX_IP/32 via $RX_A_IP"
docker exec $KX_ID /bin/sh -c "iptables -t nat -F"
docker exec $KX_ID /bin/sh -c "iptables -F"

Write-Host "`n[5] Configurando SX..."

docker exec $SX_ID /bin/sh -c "ip route del $HX_IP/32 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ip route del $KX_IP/32 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ip route add $HX_IP/32 via $RX_B_IP"
docker exec $SX_ID /bin/sh -c "ip route add $KX_IP/32 via $RX_B_IP"

Write-Host "`n[6] Comprobaciones..."

Write-Host "`n--- Ruta en HX ---"
docker exec $HX_ID /bin/sh -c "ip route"

Write-Host "`n--- Ruta en KX ---"
docker exec $KX_ID /bin/sh -c "ip route"

Write-Host "`n--- Ruta en SX ---"
docker exec $SX_ID /bin/sh -c "ip route"

Write-Host "`n--- Prueba de conectividad HX -> SX ---"
docker exec $HX_ID /bin/sh -c "ping -c 3 $SX_IP"

Write-Host "`n--- Prueba HTTP HX -> SX ---"
docker exec $HX_ID /bin/sh -c "curl -m 5 http://www.practicamucs.com/login.html"

Write-Host "`n=== Inicializacion completada ==="
Write-Host "Escenario base preparado."
Write-Host "Las actividades de la practica se realizan manualmente siguiendo el guion de CappTheFlag."