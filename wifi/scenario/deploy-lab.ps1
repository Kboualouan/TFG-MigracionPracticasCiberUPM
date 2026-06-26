Write-Host "=== Despliegue automatico del laboratorio WiFi Docker Swarm ==="

$stack = "wifilab"

Write-Host "`n[1] Construyendo imagen del atacante WiFi..."
docker build -t tfg-wifi-attacker:latest .\attacker

Write-Host "`n[2] Eliminando stack anterior si existe..."
docker stack rm $stack 2>$null

Write-Host "`nEsperando a que desaparezcan servicios y redes..."
Start-Sleep -Seconds 8

Write-Host "`n[3] Desplegando stack..."
docker stack deploy -c .\stack.yml $stack

Write-Host "`n[4] Esperando a que el servicio arranque..."
Start-Sleep -Seconds 8

Write-Host "`n[5] Estado de servicios:"
docker service ls | Select-String $stack

Write-Host "`n[6] Contenedores activos:"
docker ps --filter "name=$stack"

Write-Host "`n=== Laboratorio WiFi desplegado ==="
Write-Host "Para entrar al atacante:"
Write-Host "docker exec -it <ID_CONTENEDOR_ATTACKER> /bin/sh"