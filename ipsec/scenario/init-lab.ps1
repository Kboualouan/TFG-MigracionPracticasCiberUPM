Write-Host "=== Inicializando laboratorio IPSec Docker Swarm ==="

$stack = "ipseclab"

function Get-ContainerIdByServiceName {
    param([string]$service)

    $container = docker ps --format "{{.ID}} {{.Names}}" | Select-String "${stack}_${service}\."
    if (-not $container) {
        throw "No se ha encontrado contenedor para el servicio $service"
    }

    return ($container.ToString().Split(" ")[0])
}

function Get-IpByPrefix {
    param(
        [string]$containerId,
        [string]$prefix
    )

    $ipsRaw = docker exec $containerId /bin/sh -c "hostname -I"
    $ips = $ipsRaw.Trim().Split(" ")

    foreach ($ip in $ips) {
        if ($ip.StartsWith($prefix)) {
            return $ip.Trim()
        }
    }

    throw "No se ha encontrado IP con prefijo $prefix en el contenedor $containerId. IPs vistas: $ipsRaw"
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

$HX_IP   = Get-IpByPrefix $HX_ID "10.20.1."
$KX_IP   = Get-IpByPrefix $KX_ID "10.20.1."
$RX_A_IP = Get-IpByPrefix $RX_ID "10.20.1."
$RX_B_IP = Get-IpByPrefix $RX_ID "10.20.2."
$SX_IP   = Get-IpByPrefix $SX_ID "10.20.2."

Write-Host "HX_IP   = $HX_IP"
Write-Host "KX_IP   = $KX_IP"
Write-Host "RX_A_IP = $RX_A_IP"
Write-Host "RX_B_IP = $RX_B_IP"
Write-Host "SX_IP   = $SX_IP"

Write-Host "`n[3] Comprobando forwarding en RX y KX..."

Write-Host "RX ip_forward:"
docker exec $RX_ID /bin/sh -c "cat /proc/sys/net/ipv4/ip_forward"

Write-Host "KX ip_forward:"
docker exec $KX_ID /bin/sh -c "cat /proc/sys/net/ipv4/ip_forward"

Write-Host "`n[4] Configurando rutas en HX..."

docker exec $HX_ID /bin/sh -c "ip route del $SX_IP 2>/dev/null || true"
docker exec $HX_ID /bin/sh -c "ip route replace $SX_IP via $KX_IP dev eth0"

docker exec $HX_ID /bin/sh -c "grep -v 'practicaipsec.local' /etc/hosts > /tmp/hosts.tmp 2>/dev/null || cp /etc/hosts /tmp/hosts.tmp; cat /tmp/hosts.tmp > /etc/hosts; echo '$SX_IP practicaipsec.local' >> /etc/hosts"

Write-Host "`n[5] Configurando rutas en KX..."

docker exec $KX_ID /bin/sh -c "ip route del $SX_IP 2>/dev/null || true"
docker exec $KX_ID /bin/sh -c "ip route replace $SX_IP via $RX_A_IP dev eth0"

Write-Host "`n[6] Configurando rutas en SX..."

docker exec $SX_ID /bin/sh -c "ip route del $HX_IP 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ip route del $KX_IP 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ip route replace $HX_IP via $RX_B_IP dev eth0"
docker exec $SX_ID /bin/sh -c "ip route replace $KX_IP via $RX_B_IP dev eth0"

Write-Host "`n[7] Limpiando configuracion IPsec anterior..."

docker exec $HX_ID /bin/sh -c "ipsec down lab 2>/dev/null || true; ipsec stop 2>/dev/null || true; ip xfrm state flush 2>/dev/null || true; ip xfrm policy flush 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ipsec down lab 2>/dev/null || true; ipsec stop 2>/dev/null || true; ip xfrm state flush 2>/dev/null || true; ip xfrm policy flush 2>/dev/null || true"

Write-Host "`n[8] Rutas resultantes..."

Write-Host "`n--- Ruta en HX ---"
docker exec $HX_ID /bin/sh -c "ip route"

Write-Host "`n--- Ruta en KX ---"
docker exec $KX_ID /bin/sh -c "ip route"

Write-Host "`n--- Ruta en SX ---"
docker exec $SX_ID /bin/sh -c "ip route"

Write-Host "`n[9] Prueba de conectividad HX -> SX..."

docker exec $HX_ID /bin/sh -c "ping -c 2 $SX_IP || true"

Write-Host "`n[10] Prueba HTTP HX -> SX..."

docker exec $HX_ID /bin/sh -c "curl --max-time 5 http://$SX_IP || true"

Write-Host "`n=== Inicializacion completada ==="
Write-Host "Escenario base listo."
Write-Host ""
Write-Host "Prueba trafico en claro desde KX con:"
Write-Host "docker exec -it $KX_ID /bin/sh"
Write-Host "tcpdump -i any -A host $SX_IP"
Write-Host ""
Write-Host "Luego, desde HX:"
Write-Host "curl http://$SX_IP"
Write-Host ""
Write-Host "El escenario inicial queda preparado para realizar las actividades del enunciado."