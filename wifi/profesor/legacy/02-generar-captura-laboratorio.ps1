Write-Host "=== Generando captura de laboratorio WiFi ==="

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
docker exec $ATTACKER_ID /bin/sh -c "mkdir -p /root/captures /root/evidencias /root/results /root/wordlists"

Write-Host "`n[2] Creando fichero de red objetivo..."
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' 'SSID: Empresa-WiFi' 'BSSID: AA:BB:CC:DD:EE:FF' 'Canal: 6' 'Seguridad: WPA2-PSK' 'Cliente asociado: 11:22:33:44:55:66' 'Objetivo de la auditoria: comprobar si la clave WiFi es vulnerable a ataque de diccionario.' > /root/captures/red_objetivo.txt"

Write-Host "`n[3] Creando diccionario de prueba..."
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' '12345678' 'password' 'password123' 'practica123' 'wifilab2026' 'universidad' 'teletrabajo' > /root/wordlists/diccionario_wifi.txt"

Write-Host "`n[4] Creando hash de laboratorio..."
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' 'SSID=Empresa-WiFi' 'BSSID=AA:BB:CC:DD:EE:FF' 'HASH_SIMULADO=WPA2-PSK-LAB' 'PASSWORD_OBJETIVO=wifilab2026' > /root/captures/hash_laboratorio.txt"

Write-Host "`n[5] Creando evidencia de limitacion tecnica..."
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' 'En Docker Swarm no se dispone de acceso directo a hardware WiFi fisico ni a modo monitor.' 'Por ello, la captura de handshake se sustituye por una captura/hash de laboratorio.' 'La practica mantiene el objetivo pedagogico: reconocer red objetivo, entender WPA/WPA2-PSK, aplicar ataque de diccionario y analizar resultados.' > /root/evidencias/limitacion_docker_wifi.txt"

Write-Host "`n[6] Mostrando ficheros generados..."
docker exec $ATTACKER_ID /bin/sh -c "ls -l /root/captures; echo ''; ls -l /root/evidencias; echo ''; ls -l /root/wordlists"

Write-Host "`n=== Captura de laboratorio generada ==="