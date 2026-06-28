Write-Host "=== Preparando practica WiFi ==="

$stack = "wifilab"

function Get-ContainerIdByServiceName {
    param([string]$service)

    $container = docker ps --format "{{.ID}} {{.Names}}" | Select-String "${stack}_${service}\."
    if (-not $container) {
        throw "No se ha encontrado contenedor para el servicio $service"
    }

    return ($container.ToString().Split(" ")[0])
}

$ATTACKER_ID = Get-ContainerIdByServiceName "attacker"

Write-Host "Atacante WiFi = $ATTACKER_ID"

Write-Host "`n[1] Creando directorios..."
docker exec $ATTACKER_ID /bin/sh -c "mkdir -p /root/captures /root/wordlists /root/results /root/evidencias"

Write-Host "`n[2] Creando diccionario de prueba..."
docker exec $ATTACKER_ID /bin/sh -c "cat > /root/wordlists/diccionario_wifi.txt <<'EOF'
12345678
password
password123
practica123
wifilab2026
universidad
teletrabajo
EOF"

Write-Host "`n[3] Comprobando herramientas..."
docker exec $ATTACKER_ID /bin/sh -c "which aircrack-ng && which hcxpcapngtool && which hashcat && which john && which tcpdump && which tshark"

Write-Host "`n[4] Comprobando interfaces WiFi reales..."
docker exec $ATTACKER_ID /bin/sh -c "iw dev 2>/dev/null || true; airmon-ng || true"

Write-Host "`n=== Preparacion completada ==="
Write-Host "Resultado esperado:"
Write-Host "- Herramientas instaladas correctamente."
Write-Host "- No apareceran interfaces WiFi reales porque Docker Swarm no expone hardware wireless."
Write-Host "- La practica continuara con una captura de laboratorio/simulada."