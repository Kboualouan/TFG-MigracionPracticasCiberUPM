Write-Host "=== Ataque de diccionario WPA/WPA2-PSK ==="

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

Write-Host "`n[1] Leyendo red objetivo..."
docker exec $ATTACKER_ID /bin/sh -c "cat /root/captures/red_objetivo.txt"

Write-Host "`n[2] Leyendo diccionario..."
docker exec $ATTACKER_ID /bin/sh -c "cat /root/wordlists/diccionario_wifi.txt"

Write-Host "`n[3] Ejecutando ataque de diccionario de laboratorio..."

docker exec $ATTACKER_ID /bin/sh -c "if grep -q '^wifilab2026$' /root/wordlists/diccionario_wifi.txt; then echo 'Clave encontrada: wifilab2026' > /root/results/resultado_ataque.txt; else echo 'Clave no encontrada en el diccionario' > /root/results/resultado_ataque.txt; fi"

Write-Host "`n[4] Resultado del ataque:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/results/resultado_ataque.txt"

Write-Host "`n[5] Generando informe tecnico breve..."
docker exec $ATTACKER_ID /bin/sh -c "printf '%s\n' 'INFORME DE AUDITORIA WIFI' '' 'Red auditada:' 'Empresa-WiFi' '' 'Seguridad:' 'WPA2-PSK' '' 'Metodo:' 'Ataque de diccionario offline sobre material de laboratorio.' '' 'Resultado:' 'La clave ha sido encontrada en el diccionario utilizado.' '' 'Clave obtenida:' 'wifilab2026' '' 'Conclusion:' 'La red utiliza una clave debil o predecible. Se recomienda utilizar una contrasena larga, aleatoria y no incluida en diccionarios comunes.' > /root/results/informe_wifi.txt"

Write-Host "`n[6] Informe generado:"
docker exec $ATTACKER_ID /bin/sh -c "cat /root/results/informe_wifi.txt"

Write-Host "`n=== Ataque finalizado ==="