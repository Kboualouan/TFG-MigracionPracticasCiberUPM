Write-Host "=== Evidencias de la practica WiFi ==="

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

Write-Host "`n[1] Herramientas instaladas:"
docker exec $ATTACKER_ID /bin/sh -c "which aircrack-ng"
docker exec $ATTACKER_ID /bin/sh -c "which airodump-ng"
docker exec $ATTACKER_ID /bin/sh -c "which aireplay-ng"
docker exec $ATTACKER_ID /bin/sh -c "which hcxpcapngtool"
docker exec $ATTACKER_ID /bin/sh -c "which hashcat"
docker exec $ATTACKER_ID /bin/sh -c "which john"
docker exec $ATTACKER_ID /bin/sh -c "which tcpdump"
docker exec $ATTACKER_ID /bin/sh -c "which tshark"

Write-Host "`n[2] Versiones principales:"
docker exec $ATTACKER_ID /bin/sh -c "aircrack-ng --help | head -5"
docker exec $ATTACKER_ID /bin/sh -c "hashcat --version"
docker exec $ATTACKER_ID /bin/sh -c "hcxpcapngtool --help | head -5"

Write-Host "`n[3] Limitacion tecnica:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/evidencias/limitacion_docker_wifi.txt"

Write-Host "`n[4] Red objetivo WPA/WPA2:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/captures/red_objetivo.txt"

Write-Host "`n[5] Hash/captura de laboratorio WPA/WPA2:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/captures/hash_laboratorio.txt"

Write-Host "`n[6] Resultado del ataque WPA/WPA2:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/results/resultado_ataque.txt"

Write-Host "`n[7] Informe WPA/WPA2:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/results/informe_wifi.txt"

Write-Host "`n[8] Captura WEP de laboratorio:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/captures/wep_capture_info.txt"

Write-Host "`n[9] IVs WEP de laboratorio:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/captures/wep_ivs.txt"

Write-Host "`n[10] Explicacion tecnica WEP:"
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' 'WEP se considera inseguro porque reutiliza vectores de inicializacion IV y permite recuperar la clave cuando se capturan suficientes paquetes.' 'En una practica real se usarian herramientas como airodump-ng para capturar IVs y aircrack-ng para intentar recuperar la clave.' 'En Docker Swarm no hay modo monitor ni trafico 802.11 real, por lo que esta parte se representa mediante evidencias de laboratorio.'"

Write-Host "`n[11] Resultado esperado WEP:"
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' 'Resultado pedagogico: el alumno debe identificar que WEP es vulnerable y que su uso no es recomendable.' 'Medida recomendada: sustituir WEP por WPA2/WPA3 con clave robusta.'"

Write-Host "`n=== Fin de evidencias ==="