Write-Host "=== Despliegue automatico del laboratorio IPSec Docker Swarm ==="

$stack = "ipseclab"

$requiredImages = @("tfg-hx:latest", "tfg-kx:latest", "tfg-rx:latest", "tfg-sx:latest")

foreach ($image in $requiredImages) {
    docker image inspect $image *> $null

    if ($LASTEXITCODE -ne 0) {
        throw "Falta la imagen $image. Ejecuta primero .\..\..\build-common-images.ps1"
    }
}
Write-Host "`n[1] Eliminando stack anterior si existe..."
docker stack rm $stack 2>$null

Write-Host "`nEsperando a que desaparezcan servicios del stack..."

do {
    Start-Sleep -Seconds 2
    $services = docker service ls --format "{{.Name}}" | Select-String "^${stack}_"
} while ($services)

Write-Host "Servicios eliminados."

Write-Host "`nEsperando a que desaparezcan redes del stack..."

do {
    Start-Sleep -Seconds 2
    $networks = docker network ls --format "{{.Name}}" | Select-String "^${stack}_"
} while ($networks)

Write-Host "Redes eliminadas."

Write-Host "`n[2] Desplegando stack..."
docker stack deploy -c .\stack.yml $stack

Write-Host "`nEsperando a que los servicios tengan 1/1 replicas..."

$ready = $false

for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 2

    $services = docker service ls --format "{{.Name}} {{.Replicas}}" | Select-String "^${stack}_"

    if ($services.Count -ge 4) {
        $allReady = $true

        foreach ($s in $services) {
            if ($s.ToString() -notmatch "1/1") {
                $allReady = $false
            }
        }

        if ($allReady) {
            $ready = $true
            break
        }
    }
}

if (-not $ready) {
    Write-Host "Aviso: los servicios todavia no aparecen todos como 1/1."
    Write-Host "Estado actual:"
    docker service ls
} else {
    Write-Host "Servicios listos."
}

Write-Host "`n[3] Estado de servicios:"
docker service ls

Write-Host "`n[4] Contenedores activos:"
docker ps

Write-Host "`n[5] Inicializando rutas y nombres..."
.\init-lab.ps1

Write-Host "`n=== Laboratorio IPSec desplegado e inicializado ==="
Write-Host "Escenario base listo para la practica."
Write-Host ""
Write-Host "Escenario base preparado."
Write-Host "Las actividades de configuracion, captura y analisis se realizan manualmente segun el enunciado."
Write-Host "Los scripts de validacion se encuentran en la carpeta profesor."
