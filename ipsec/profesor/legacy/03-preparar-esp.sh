#!/bin/bash

cd "$(dirname "$0")"
source ./common.sh

echo "=== Preparando IPSec ESP con strongSwan ==="

show_lab_info

echo
echo "[1] Limpiando configuracion anterior..."
clean_ipsec

echo
echo "[2] Escribiendo ipsec.conf en HX..."
docker exec "$HX_ID" sh -c "printf '%s\n' 'conn lab' '    keyexchange=ikev2' '    type=transport' '    auto=add' '    authby=psk' '    left=$HX_IP' '    leftid=$HX_IP' '    leftsubnet=$HX_IP/32' '    right=$SX_IP' '    rightid=$SX_IP' '    rightsubnet=$SX_IP/32' '    ike=aes128-sha256-ecp256!' '    esp=aes128-sha256!' > /etc/ipsec.conf"

echo
echo "[3] Escribiendo ipsec.conf en SX..."
docker exec "$SX_ID" sh -c "printf '%s\n' 'conn lab' '    keyexchange=ikev2' '    type=transport' '    auto=add' '    authby=psk' '    left=$SX_IP' '    leftid=$SX_IP' '    leftsubnet=$SX_IP/32' '    right=$HX_IP' '    rightid=$HX_IP' '    rightsubnet=$HX_IP/32' '    ike=aes128-sha256-ecp256!' '    esp=aes128-sha256!' > /etc/ipsec.conf"

echo
echo "[4] Escribiendo clave compartida..."
docker exec "$HX_ID" sh -c "printf '%s\n' '$HX_IP $SX_IP : PSK \"claveipsec\"' > /etc/ipsec.secrets"
docker exec "$SX_ID" sh -c "printf '%s\n' '$SX_IP $HX_IP : PSK \"claveipsec\"' > /etc/ipsec.secrets"

echo
echo "[5] Reiniciando strongSwan..."
docker exec "$HX_ID" sh -c "ipsec restart"
docker exec "$SX_ID" sh -c "ipsec restart"

sleep 2

echo
echo "[6] Levantando conexion desde HX..."
docker exec "$HX_ID" sh -c "ipsec up lab"

echo
echo "[7] Estado resumido en HX:"
docker exec "$HX_ID" sh -c "ipsec statusall | grep -E 'ESTABLISHED|INSTALLED|ESP SPIs|TRANSPORT|AES_CBC|10\.20'"

echo
echo "=== ESP preparado ==="
echo "Ahora el alumno debe comprobar manualmente en KX:"
echo "  tcpdump -i any esp"
echo
echo "Y desde HX generar trafico:"
echo "  ping -c 4 $SX_IP"
echo "  curl http://$SX_IP"
echo
echo "Para comprobar que ESP cifra, tambien puede usar:"
echo "  tcpdump -i any -A host $SX_IP"
echo "Con ESP no debe verse GET / HTTP/1.1 en claro."
