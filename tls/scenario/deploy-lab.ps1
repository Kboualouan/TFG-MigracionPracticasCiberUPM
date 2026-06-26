
Write-Host "=== Despliegue automatico del laboratorio TLS/IPSec ==="

$stack = "tlslab"


$requiredImages = @("tfg-hx:latest", "tfg-kx:latest", "tfg-rx:latest", "tfg-sx:latest")

foreach ($image in $requiredImages) {
    docker image inspect $image *> $null

    if ($LASTEXITCODE -ne 0) {
        throw "Falta la imagen $image. Ejecuta primero .\..\..\build-common-images.ps1"
    }
}

function Wait-UntilStackRemoved {
    Write-Host "`nEsperando a que desaparezcan servicios del stack..."

    for ($i = 0; $i -lt 30; $i++) {
        $services = docker service ls --format "{{.Name}}" | Select-String "^${stack}_"
        if (-not $services) {
            Write-Host "Servicios eliminados."
            break
        }
        Start-Sleep -Seconds 2
    }

    Write-Host "`nEsperando a que desaparezcan redes del stack..."

    for ($i = 0; $i -lt 30; $i++) {
        $networks = docker network ls --format "{{.Name}}" | Select-String "^${stack}_"
        if (-not $networks) {
            Write-Host "Redes eliminadas."
            break
        }
        Start-Sleep -Seconds 2
    }
}

function Wait-UntilServicesRunning {
    Write-Host "`nEsperando a que los servicios tengan 1/1 replicas..."

    for ($i = 0; $i -lt 40; $i++) {
        $services = docker service ls --format "{{.Name}} {{.Replicas}}" | Select-String "^${stack}_"

        if ($services) {
            $notReady = $services | Where-Object { $_ -notmatch "1/1" }

            if (-not $notReady) {
                Write-Host "Servicios listos."
                return
            }
        }

        Start-Sleep -Seconds 2
    }

    Write-Host "Aviso: algunos servicios pueden no estar listos todavia."
}

Write-Host "`n[1] Eliminando stack anterior si existe..."
docker stack rm $stack 2>$null

Wait-UntilStackRemoved

Write-Host "`n[2] Desplegando stack..."
docker stack deploy -c .\stack.yml $stack

Wait-UntilServicesRunning

Write-Host "`n[3] Estado de servicios:"
docker service ls

Write-Host "`n[4] Contenedores activos:"
docker ps

Write-Host "`n[5] Inicializando rutas y nombres..."
.\scripts\init-lab.ps1

Write-Host "`n=== Laboratorio desplegado e inicializado ==="
Write-Host "Escenario base preparado."
Write-Host "Las actividades de configuracion, captura y analisis se realizan manualmente segun el guion de CappTheFlag."
Write-Host "Los scripts de validacion se encuentran en la carpeta profesor."