Write-Host "=== Activando mTLS en el laboratorio TLS/IPSec ==="

$stack = "tlslab"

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

Write-Host "`n[1] Localizando contenedores..."

$HX_ID = Get-ContainerIdByServiceName "hx"
$SX_ID = Get-ContainerIdByServiceName "sx"

Write-Host "HX = $HX_ID"
Write-Host "SX = $SX_ID"

Write-Host "`n[2] Preparando carpeta local de certificados..."

if (-not (Test-Path ".\certs")) {
    New-Item -ItemType Directory -Path ".\certs" | Out-Null
}

Write-Host "`n[3] Generando certificado de cliente en SX..."

docker exec $SX_ID /bin/sh -c "rm -f /root/sslca/private/cliente.key /root/sslca/certs/cliente.crt /root/sslca/cliente.csr /root/sslca/cliente_ext.cnf"

docker exec $SX_ID /bin/sh -c "openssl genrsa -out /root/sslca/private/cliente.key 2048"

docker exec $SX_ID /bin/sh -c "openssl req -new -key /root/sslca/private/cliente.key -out /root/sslca/cliente.csr -subj '/C=ES/ST=Madrid/L=Madrid/O=UPM/OU=Alumno/CN=cliente'"

docker exec $SX_ID /bin/sh -c "printf 'extendedKeyUsage=clientAuth\nkeyUsage=digitalSignature\n' > /root/sslca/cliente_ext.cnf"

docker exec $SX_ID /bin/sh -c "openssl x509 -req -in /root/sslca/cliente.csr -CA /root/sslca/cacert.pem -CAkey /root/sslca/private/cakey.pem -CAcreateserial -out /root/sslca/certs/cliente.crt -days 365 -sha256 -extfile /root/sslca/cliente_ext.cnf"

Remove-Item ".\certs\cliente.crt" -Force -ErrorAction SilentlyContinue
Remove-Item ".\certs\cliente.key" -Force -ErrorAction SilentlyContinue
Remove-Item ".\certs\cacert.pem" -Force -ErrorAction SilentlyContinue

Write-Host "`n[4] Copiando certificados desde SX a Windows..."

docker cp "${SX_ID}:/root/sslca/cacert.pem" ".\certs\cacert.pem"
docker cp "${SX_ID}:/root/sslca/certs/cliente.crt" ".\certs\cliente.crt"
docker cp "${SX_ID}:/root/sslca/private/cliente.key" ".\certs\cliente.key"
if (-not (Test-Path ".\certs\cacert.pem")) {
    throw "No se ha copiado cacert.pem correctamente"
}
if (-not (Test-Path ".\certs\cliente.crt")) {
    throw "No se ha copiado cliente.crt correctamente"
}
if (-not (Test-Path ".\certs\cliente.key")) {
    throw "No se ha copiado cliente.key correctamente"
}

Write-Host "`n[5] Copiando certificados de cliente a HX..."

docker cp ".\certs\cacert.pem" "${HX_ID}:/root/cacert.pem"
docker cp ".\certs\cliente.crt" "${HX_ID}:/root/cliente.crt"
docker cp ".\certs\cliente.key" "${HX_ID}:/root/cliente.key"

Write-Host "`n[6] Configurando Apache en SX para exigir certificado cliente..."

docker exec $SX_ID /bin/sh -c "cp /etc/apache2/sites-available/default-ssl.conf /etc/apache2/sites-available/default-ssl.conf.bak.mtls 2>/dev/null || true"

docker exec $SX_ID /bin/sh -c "sed -i '/^[[:space:]]*SSLCACertificateFile /d; /^[[:space:]]*SSLVerifyClient /d; /^[[:space:]]*SSLVerifyDepth /d' /etc/apache2/sites-available/default-ssl.conf"

docker exec $SX_ID /bin/sh -c "sed -i '/^[[:space:]]*SSLCertificateKeyFile /a\        SSLCACertificateFile /root/sslca/cacert.pem\n        SSLVerifyClient require\n        SSLVerifyDepth 2' /etc/apache2/sites-available/default-ssl.conf"
Write-Host "`n[7] Comprobando sintaxis de Apache..."

docker exec $SX_ID /bin/sh -c "apache2ctl configtest"

Write-Host "`n[8] Recargando Apache..."

docker exec $SX_ID /bin/sh -c "apache2ctl graceful"

Start-Sleep -Seconds 2

Write-Host "`n[9] Comprobando certificados en HX..."

docker exec $HX_ID /bin/sh -c "ls -l /root/cacert.pem /root/cliente.crt /root/cliente.key"

Write-Host "`n[10] Prueba SIN certificado cliente. Debe fallar con 'certificate required'."

docker exec $HX_ID /bin/sh -c "curl -vk --max-time 10 https://www.practicamucs.com/login.html 2>&1 | grep -E 'Request CERT|certificate required|HTTP/1.1|curl:' || true"

Write-Host "`n[11] Prueba CON certificado cliente. Debe devolver HTTP/1.1 200 OK."

docker exec $HX_ID /bin/sh -c "curl -vk --max-time 10 --cert /root/cliente.crt --key /root/cliente.key --cacert /root/cacert.pem https://www.practicamucs.com/login.html 2>&1 | grep -E 'Request CERT|CERT verify|HTTP/1.1 200 OK|Login practica|curl:' || true"

Write-Host "`n=== mTLS activado ==="
Write-Host "Resultado esperado:"
Write-Host "- Sin certificado: fallo con certificate required"
Write-Host "- Con certificado: HTTP/1.1 200 OK"