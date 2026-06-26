#!/usr/bin/env bash

mkdir -p /lab/wifi/bin /lab/wifi/capturas /lab/wifi/diccionarios

export PATH="/lab/wifi/bin:$PATH"

cat > /lab/wifi/bin/airodump-ng <<'EOS'
#!/usr/bin/env bash
ARGS="$*"

if [ "$ARGS" = "wlan1mon" ]; then
cat <<'OUT'

 CH  1 ][ Elapsed: 24 s ][ 2026-06-01

 BSSID              PWR  Beacons    #Data, #/s  CH  MB   ENC  CIPHER AUTH ESSID

 F0:9F:C2:AA:19:29  -29      142       87    2   1  54e  WEP  WEP         wifi-wep
 F0:9F:C2:71:22:12  -41      118       12    0   6  54e  WPA2 CCMP   PSK  wifi-psk

 BSSID              STATION            PWR   Rate    Lost   Frames  Notes

 F0:9F:C2:AA:19:29  02:00:00:00:01:00  -35   54e-54e    0       52
 F0:9F:C2:71:22:12  02:AA:BB:CC:DD:EE  -43   54e-54e    0       31

OUT
elif [ "$ARGS" = "--bssid F0:9F:C2:71:22:12 -c 6 -w /lab/wifi/capturas/wifi_wpa wlan1mon" ]; then
touch /lab/wifi/capturas/wifi_wpa.cap
cat <<'OUT'

 CH  6 ][ Elapsed: 52 s ][ 2026-06-01

 BSSID              PWR RXQ  Beacons    #Data, #/s  CH  MB   ENC  CIPHER AUTH ESSID

 F0:9F:C2:71:22:12  -41 100      356      127    3   6  54e  WPA2 CCMP   PSK  wifi-psk

 BSSID              STATION            PWR   Rate    Lost   Frames  Notes

 F0:9F:C2:71:22:12  02:AA:BB:CC:DD:EE  -43   54e-54e    0      412  WPA handshake: F0:9F:C2:71:22:12

 WPA handshake: F0:9F:C2:71:22:12

OUT
else
echo "Comando no reconocido para esta parte WPA."
echo "Comandos válidos:"
echo "  airodump-ng wlan1mon"
echo "  airodump-ng --bssid F0:9F:C2:71:22:12 -c 6 -w /lab/wifi/capturas/wifi_wpa wlan1mon"
fi
EOS

cat > /lab/wifi/bin/aireplay-ng <<'EOS'
#!/usr/bin/env bash
ARGS="$*"

if [ "$ARGS" = "--deauth 15 -a F0:9F:C2:71:22:12 wlan1mon" ]; then
cat <<'OUT'
10:14:01  Waiting for beacon frame (BSSID: F0:9F:C2:71:22:12) on channel 6
10:14:02  Sending 64 directed DeAuth. STMAC: [02:AA:BB:CC:DD:EE] [ 0|64 ACKs]
10:14:03  Sending 64 directed DeAuth. STMAC: [02:AA:BB:CC:DD:EE] [ 0|64 ACKs]
10:14:04  Sending 64 directed DeAuth. STMAC: [02:AA:BB:CC:DD:EE] [ 0|64 ACKs]
10:14:05  Deauthentication attack completed.
OUT
else
echo "Comando no reconocido para esta parte WPA."
echo "Comando válido:"
echo "  aireplay-ng --deauth 15 -a F0:9F:C2:71:22:12 wlan1mon"
fi
EOS

cat > /lab/wifi/bin/aircrack-ng <<'EOS'
#!/usr/bin/env bash
ARGS="$*"

if [ "$ARGS" = "-w /lab/wifi/diccionarios/diccionario_wifi.txt /lab/wifi/capturas/wifi_wpa.cap" ]; then
cat <<'OUT'
Opening /lab/wifi/capturas/wifi_wpa.cap
Reading packets, please wait...

                                 Aircrack-ng 1.7

                   [00:00:04] 7421/9823 keys tested (1855.25 k/s)

                         KEY FOUND! [ wifilab2026 ]

      Master Key     : 11 22 33 44 55 66 77 88 99 AA BB CC DD EE FF 00
      Transient Key  : AA BB CC DD EE FF 00 11 22 33 44 55 66 77 88 99
      EAPOL HMAC     : 8A 7D 91 4B 26 5C 3A 10 92 EF 44 11 20 6B 71 AA

OUT
else
echo "Comando no reconocido para esta parte WPA."
echo "Comando válido:"
echo "  aircrack-ng -w /lab/wifi/diccionarios/diccionario_wifi.txt /lab/wifi/capturas/wifi_wpa.cap"
fi
EOS

chmod +x /lab/wifi/bin/airodump-ng /lab/wifi/bin/aireplay-ng /lab/wifi/bin/aircrack-ng

echo "Parte 2 WPA activada."
echo "Ahora puedes usar:"
echo "  airodump-ng wlan1mon"
echo "  airodump-ng --bssid F0:9F:C2:71:22:12 -c 6 -w /lab/wifi/capturas/wifi_wpa wlan1mon"
echo "  aireplay-ng --deauth 15 -a F0:9F:C2:71:22:12 wlan1mon"
echo "  aircrack-ng -w /lab/wifi/diccionarios/diccionario_wifi.txt /lab/wifi/capturas/wifi_wpa.cap"
