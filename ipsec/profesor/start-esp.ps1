Write-Host "=== Activando IPsec ESP con strongSwan ==="

$stack = "ipseclab"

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

Write-Host "`n[2] Escribiendo ipsec.conf en HX..."
docker exec $HX_ID /bin/sh -c "printf '%s\n' 'conn lab' '    keyexchange=ikev2' '    type=transport' '    auto=add' '    authby=psk' '    left=$HX_IP' '    leftid=$HX_IP' '    leftsubnet=$HX_IP/32' '    right=$SX_IP' '    rightid=$SX_IP' '    rightsubnet=$SX_IP/32' '    ike=aes128-sha256-ecp256!' '    esp=aes128-sha256!' > /etc/ipsec.conf"

Write-Host "`n[3] Escribiendo ipsec.conf en SX..."
docker exec $SX_ID /bin/sh -c "printf '%s\n' 'conn lab' '    keyexchange=ikev2' '    type=transport' '    auto=add' '    authby=psk' '    left=$SX_IP' '    leftid=$SX_IP' '    leftsubnet=$SX_IP/32' '    right=$HX_IP' '    rightid=$HX_IP' '    rightsubnet=$HX_IP/32' '    ike=aes128-sha256-ecp256!' '    esp=aes128-sha256!' > /etc/ipsec.conf"

Write-Host "`n[4] Escribiendo clave compartida en HX y SX..."
docker exec $HX_ID /bin/sh -c "printf '%s\n' '$HX_IP $SX_IP : PSK `"claveipsec`"' > /etc/ipsec.secrets"
docker exec $SX_ID /bin/sh -c "printf '%s\n' '$SX_IP $HX_IP : PSK `"claveipsec`"' > /etc/ipsec.secrets"

Write-Host "`n[5] Mostrando configuracion generada en HX..."
docker exec $HX_ID /bin/sh -c "nl -ba /etc/ipsec.conf; echo '---'; cat /etc/ipsec.secrets"

Write-Host "`n[6] Mostrando configuracion generada en SX..."
docker exec $SX_ID /bin/sh -c "nl -ba /etc/ipsec.conf; echo '---'; cat /etc/ipsec.secrets"

Write-Host "`n[7] Reiniciando strongSwan..."
docker exec $HX_ID /bin/sh -c "ipsec restart"
docker exec $SX_ID /bin/sh -c "ipsec restart"

Start-Sleep -Seconds 2

Write-Host "`n[8] Levantando tunel desde HX..."
docker exec $HX_ID /bin/sh -c "ipsec up lab"

Write-Host "`n[9] Estado IPsec en HX:"
docker exec $HX_ID /bin/sh -c "ipsec statusall | grep -E 'ESTABLISHED|INSTALLED|ESP SPIs|TRANSPORT|AES_CBC|10\.20'"

Write-Host "`n[10] Prueba de conectividad ESP HX -> SX:"
docker exec $HX_ID /bin/sh -c "ping -c 4 $SX_IP"
docker exec $HX_ID /bin/sh -c "curl http://$SX_IP"

Write-Host "`n=== ESP activado correctamente ==="
Write-Host ""
Write-Host "Comprobacion en KX:"
Write-Host "1. Ejecuta:"
Write-Host "   tcpdump -i any esp"
Write-Host ""
Write-Host "   Resultado esperado:"
Write-Host "   Debe aparecer trafico ESP."
Write-Host ""
Write-Host "2. Ejecuta tambien:"
Write-Host "   tcpdump -i any -A host $SX_IP"
Write-Host ""
Write-Host "   Resultado esperado:"
Write-Host "   NO debe verse GET / HTTP/1.1."
Write-Host "   Esto demuestra que ESP cifra el trafico protegido."
Write-Host ""
Write-Host "FLAG 3:"
Write-Host "IPSEC{ESP_CIFRA}"