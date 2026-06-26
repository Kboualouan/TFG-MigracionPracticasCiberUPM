#!/bin/bash
source /lab/ipsec/common.sh
set -e

echo "=== COMPROBACION DEL ENTORNO IPSEC ==="
echo ""

echo "[1] Contenedores activos relacionados con IPSec:"
docker ps --format "table {{.ID}}\t{{.Image}}\t{{.Names}}\t{{.Status}}" | grep -E "ipseclab|ipsec" || true

echo ""
echo "[2] Servicios Swarm:"
docker service ls | grep ipseclab || true

echo ""
echo "[3] Redes Docker:"
docker network ls | grep ipseclab || true

echo ""
echo "[4] IPs de los contenedores principales:"

for service in hx kx rx sx
do
    id=$(docker ps --format "{{.ID}} {{.Names}}" | awk "/ipseclab_${service}\./ {print \$1; exit}")

    if [ -z "$id" ]; then
        echo "$service: NO encontrado"
    else
        echo -n "$service ($id): "
        docker exec "$id" hostname -I
    fi
done

echo ""
echo "[5] Rutas de HX:"
HX_ID=$(docker ps --format "{{.ID}} {{.Names}}" | awk "/ipseclab_hx\./ {print \$1; exit}")
if [ -n "$HX_ID" ]; then
    docker exec "$HX_ID" ip route
else
    echo "HX no encontrado"
fi

echo ""
echo "[6] Prueba de conectividad HX -> SX:"
SX_IP=$(docker ps --format "{{.ID}} {{.Names}}" | awk "/ipseclab_sx\./ {print \$1; exit}" | xargs -r docker exec | awk '{print $1}')
if [ -n "$HX_ID" ] && [ -n "$SX_IP" ]; then
    docker exec "$HX_ID" ping -c 2 "$SX_IP" || true
    docker exec "$HX_ID" curl -s "http://$SX_IP" || true
else
    echo "No se ha podido probar conectividad porque falta HX o SX."
fi

echo ""
echo "=== FIN DE COMPROBACION ==="
echo "Si ves hx, kx, rx y sx activos, el entorno base esta preparado."
echo ""
echo "FLAG 1 se obtiene despues de demostrar trafico HTTP en claro desde KX:"
echo "IPSEC{MITM_HTTP_CLARO}"
