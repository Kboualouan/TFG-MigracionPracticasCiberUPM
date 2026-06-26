Write-Host "=== Desactivando MITM y restaurando escenario base ===" -ForegroundColor Cyan

function Get-ContainerIdByService {
    param([string]$ServiceName)

    $id = docker ps -q --filter "name=tlslab_$ServiceName"
    if (-not $id) {
        throw "No se ha encontrado contenedor para el servicio $ServiceName"
    }
    return $id
}

function Get-ContainerIpInNetwork {
    param(
        [string]$ContainerId,
        [string]$NetworkName
    )

    $inspect = docker inspect $ContainerId | ConvertFrom-Json
    $ipWithMask = $inspect[0].NetworkSettings.Networks.$NetworkName.IPAddress

    if (-not $ipWithMask) {
        throw "No se ha podido obtener IP de $ContainerId en $NetworkName"
    }

    return $ipWithMask
}

Write-Host "`n[1] Obteniendo contenedores..."

$HX = Get-ContainerIdByService "hx"
$KX = Get-ContainerIdByService "kx"
$RX = Get-ContainerIdByService "rx"
$SX = Get-ContainerIdByService "sx"

Write-Host "HX = $HX"
Write-Host "KX = $KX"
Write-Host "RX = $RX"
Write-Host "SX = $SX"

Write-Host "`n[2] Obteniendo IPs actuales..."

$HX_IP   = Get-ContainerIpInNetwork $HX "tlslab_red_a"
$KX_IP   = Get-ContainerIpInNetwork $KX "tlslab_red_a"
$RX_A_IP = Get-ContainerIpInNetwork $RX "tlslab_red_a"
$RX_B_IP = Get-ContainerIpInNetwork $RX "tlslab_red_b"
$SX_IP   = Get-ContainerIpInNetwork $SX "tlslab_red_b"

Write-Host "HX_IP   = $HX_IP"
Write-Host "KX_IP   = $KX_IP"
Write-Host "RX_A_IP = $RX_A_IP"
Write-Host "RX_B_IP = $RX_B_IP"
Write-Host "SX_IP   = $SX_IP"

Write-Host "`n[3] Parando sslsplit en KX si estaba activo..."
docker exec $KX /bin/sh -c "pkill -f sslsplit 2>/dev/null || true"

Write-Host "`n[4] Limpiando reglas NAT de KX..."
docker exec $KX /bin/sh -c "iptables -t nat -F || true"
docker exec $KX /bin/sh -c "iptables -F || true"
docker exec $KX /bin/sh -c "iptables -P FORWARD ACCEPT || true"

Write-Host "`n[5] Restaurando rutas normales..."

docker exec $HX /bin/sh -c "ip route del $SX_IP 2>/dev/null || true"
docker exec $HX /bin/sh -c "ip route replace $SX_IP via $RX_A_IP dev eth0"

docker exec $KX /bin/sh -c "ip route del $SX_IP 2>/dev/null || true"
docker exec $KX /bin/sh -c "ip route replace $SX_IP via $RX_A_IP dev eth0"

docker exec $SX /bin/sh -c "ip route replace $HX_IP via $RX_B_IP dev eth0"
docker exec $SX /bin/sh -c "ip route replace $KX_IP via $RX_B_IP dev eth0"

Write-Host "`n[6] Asegurando forwarding en RX..."
docker exec $RX /bin/sh -c "echo 1 > /proc/sys/net/ipv4/ip_forward || true"
docker exec $RX /bin/sh -c "iptables -P FORWARD ACCEPT || true"
docker exec $RX /bin/sh -c "iptables -F FORWARD || true"

Write-Host "`n[7] Comprobaciones..."

Write-Host "`n--- Ruta en HX ---"
docker exec $HX /bin/sh -c "ip route"

Write-Host "`n--- Ping HX -> SX ---"
docker exec $HX /bin/sh -c "ping -c 3 $SX_IP"

Write-Host "`n--- HTTP HX -> SX ---"
docker exec $HX /bin/sh -c "curl --connect-timeout 5 http://www.practicamucs.com/login.html"

Write-Host "`n--- HTTPS HX -> SX ---"
docker exec $HX /bin/sh -c "curl -k --connect-timeout 5 https://www.practicamucs.com/login.html"

Write-Host "`n=== MITM desactivado. Escenario base restaurado ===" -ForegroundColor Green