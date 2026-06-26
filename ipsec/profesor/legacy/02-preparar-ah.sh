#!/bin/bash

cd "$(dirname "$0")"
source ./common.sh

echo "=== Preparando IPSec AH manual ==="

show_lab_info

echo
echo "[1] Limpiando configuracion anterior..."
clean_ipsec

echo
echo "[2] Configurando estados AH en HX..."
docker exec "$HX_ID" sh -c "ip xfrm state add src $HX_IP dst $SX_IP proto ah spi 0x200 auth 'hmac(md5)' 0x11111111111111111111111111111111 mode transport"
docker exec "$HX_ID" sh -c "ip xfrm state add src $SX_IP dst $HX_IP proto ah spi 0x300 auth 'hmac(md5)' 0x22222222222222222222222222222222 mode transport"

docker exec "$HX_ID" sh -c "ip xfrm policy add src $HX_IP dst $SX_IP dir out tmpl src $HX_IP dst $SX_IP proto ah mode transport"
docker exec "$HX_ID" sh -c "ip xfrm policy add src $SX_IP dst $HX_IP dir in tmpl src $SX_IP dst $HX_IP proto ah mode transport"

echo
echo "[3] Configurando estados AH en SX..."
docker exec "$SX_ID" sh -c "ip xfrm state add src $HX_IP dst $SX_IP proto ah spi 0x200 auth 'hmac(md5)' 0x11111111111111111111111111111111 mode transport"
docker exec "$SX_ID" sh -c "ip xfrm state add src $SX_IP dst $HX_IP proto ah spi 0x300 auth 'hmac(md5)' 0x22222222222222222222222222222222 mode transport"

docker exec "$SX_ID" sh -c "ip xfrm policy add src $HX_IP dst $SX_IP dir in tmpl src $HX_IP dst $SX_IP proto ah mode transport"
docker exec "$SX_ID" sh -c "ip xfrm policy add src $SX_IP dst $HX_IP dir out tmpl src $SX_IP dst $HX_IP proto ah mode transport"

echo
echo "[4] Estado XFRM en HX:"
docker exec "$HX_ID" sh -c "ip xfrm state"
docker exec "$HX_ID" sh -c "ip xfrm policy"

echo
echo "=== AH preparado ==="
echo "Ahora el alumno debe comprobar manualmente en KX:"
echo "  tcpdump -i any -n proto 51"
echo "Y despues probar trafico desde HX:"
echo "  ping -c 4 $SX_IP"
echo "  curl http://$SX_IP"
echo
echo "Tambien debe comprobar que AH no cifra:"
echo "  tcpdump -i any -A host $SX_IP"
