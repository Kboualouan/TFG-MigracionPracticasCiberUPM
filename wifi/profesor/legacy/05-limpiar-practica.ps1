Write-Host "=== Limpiando practica WiFi ==="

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

Write-Host "`n[1] Eliminando resultados anteriores..."
docker exec $ATTACKER_ID /bin/sh -c "rm -rf /root/results/*"

Write-Host "`n[2] Estado final:"
docker exec $ATTACKER_ID /bin/sh -c "ls -l /root/results"

Write-Host "`n=== Limpieza completada ==="