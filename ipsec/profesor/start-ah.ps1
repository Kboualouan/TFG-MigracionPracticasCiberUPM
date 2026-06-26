Write-Host "=== Activando IPsec AH manual ==="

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

$HX_ID = Get-ContainerIdByServiceName "hx"
$SX_ID = Get-ContainerIdByServiceName "sx"

$HX_IP = Get-IpByPrefix $HX_ID "10.20.1."
$SX_IP = Get-IpByPrefix $SX_ID "10.20.2."

Write-Host "HX = $HX_ID / $HX_IP"
Write-Host "SX = $SX_ID / $SX_IP"

Write-Host "`n[1] Limpiando configuracion anterior AH/ESP..."
docker exec $HX_ID /bin/sh -c "ipsec down lab 2>/dev/null || true; ipsec stop 2>/dev/null || true; ip xfrm state flush 2>/dev/null || true; ip xfrm policy flush 2>/dev/null || true"
docker exec $SX_ID /bin/sh -c "ipsec down lab 2>/dev/null || true; ipsec stop 2>/dev/null || true; ip xfrm state flush 2>/dev/null || true; ip xfrm policy flush 2>/dev/null || true"

Write-Host "`n[2] Configurando AH en HX..."
docker exec $HX_ID /bin/sh -c "ip xfrm state add src $HX_IP dst $SX_IP proto ah spi 0x200 auth 'hmac(md5)' 0x11111111111111111111111111111111 mode transport"
docker exec $HX_ID /bin/sh -c "ip xfrm state add src $SX_IP dst $HX_IP proto ah spi 0x300 auth 'hmac(md5)' 0x22222222222222222222222222222222 mode transport"

docker exec $HX_ID /bin/sh -c "ip xfrm policy add src $HX_IP dst $SX_IP dir out tmpl src $HX_IP dst $SX_IP proto ah mode transport"
docker exec $HX_ID /bin/sh -c "ip xfrm policy add src $SX_IP dst $HX_IP dir in tmpl src $SX_IP dst $HX_IP proto ah mode transport"

Write-Host "`n[3] Configurando AH en SX..."
docker exec $SX_ID /bin/sh -c "ip xfrm state add src $HX_IP dst $SX_IP proto ah spi 0x200 auth 'hmac(md5)' 0x11111111111111111111111111111111 mode transport"
docker exec $SX_ID /bin/sh -c "ip xfrm state add src $SX_IP dst $HX_IP proto ah spi 0x300 auth 'hmac(md5)' 0x22222222222222222222222222222222 mode transport"

docker exec $SX_ID /bin/sh -c "ip xfrm policy add src $HX_IP dst $SX_IP dir in tmpl src $HX_IP dst $SX_IP proto ah mode transport"
docker exec $SX_ID /bin/sh -c "ip xfrm policy add src $SX_IP dst $HX_IP dir out tmpl src $SX_IP dst $HX_IP proto ah mode transport"

Write-Host "`n[4] Estado XFRM en HX:"
docker exec $HX_ID /bin/sh -c "ip xfrm state"
docker exec $HX_ID /bin/sh -c "ip xfrm policy"

Write-Host "`n[5] Estado XFRM en SX:"
docker exec $SX_ID /bin/sh -c "ip xfrm state"
docker exec $SX_ID /bin/sh -c "ip xfrm policy"

Write-Host "`n[6] Prueba de conectividad AH HX -> SX:"
docker exec $HX_ID /bin/sh -c "ping -c 4 $SX_IP"
docker exec $HX_ID /bin/sh -c "curl http://$SX_IP"

Write-Host "`n=== AH activado correctamente ==="
Write-Host ""
Write-Host "Comprobacion en KX:"
Write-Host "1. Ejecuta:"
Write-Host "   tcpdump -i any -n proto 51"
Write-Host ""
Write-Host "   Resultado esperado:"
Write-Host "   Debe aparecer trafico AH, es decir, paquetes con protocolo 51."
Write-Host ""
Write-Host "2. Ejecuta tambien:"
Write-Host "   tcpdump -i any -A host $SX_IP"
Write-Host ""
Write-Host "   Resultado esperado:"
Write-Host "   Puede seguir viendose GET / HTTP/1.1."
Write-Host "   Esto demuestra que AH autentica el trafico, pero NO lo cifra."
Write-Host ""
Write-Host "FLAG 2:"
Write-Host "IPSEC{AH_NO_CIFRA}"