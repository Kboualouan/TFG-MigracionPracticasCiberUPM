Write-Host "=== Deteniendo laboratorio TLS/IPSec ==="

$stack = "tlslab"

docker stack rm $stack

Write-Host "`nStack eliminado."
Write-Host "Docker puede tardar unos segundos en borrar servicios y redes."
Write-Host ""
Write-Host "Comprueba con:"
Write-Host "docker service ls"
Write-Host "docker network ls"