# TFG — Migración de prácticas de ciberseguridad a entornos virtualizados

Repositorio desarrollado como parte del Trabajo Fin de Grado:

**«Diseño y desarrollo de prácticas de ciberseguridad virtualizadas para entornos docentes»**

El objetivo del proyecto es adaptar prácticas docentes de ciberseguridad originalmente diseñadas para máquinas virtuales a una infraestructura basada en contenedores Docker, facilitando su despliegue, repetibilidad y acceso remoto.

El repositorio contiene cuatro prácticas:

* IPsec
* SSL/TLS
* WiFi
* BGP

Los laboratorios IPsec y TLS se despliegan mediante Docker Swarm.
Las estaciones gráficas, la práctica WiFi y la práctica BGP utilizan Docker Compose.

---

## 1. Alcance del repositorio

Este repositorio contiene:

* Dockerfiles de las imágenes utilizadas por los laboratorios.
* Ficheros de despliegue de Docker Swarm y Docker Compose.
* Configuraciones de red y de los servicios.
* Scripts de inicialización y restauración.
* Estaciones de trabajo gráficas compatibles con VNC.
* Material visible para el alumno.
* Herramientas de apoyo para el profesor.
* La implementación de los escenarios IPsec, TLS, WiFi y BGP.

Apache Guacamole y CappTheFlag/ESCAPP son plataformas externas y no se incluyen íntegramente en este repositorio.

Las salas, preguntas, flags, soluciones, puntuaciones y cambios realizados en la base de datos de ESCAPP forman parte del trabajo realizado, pero no se almacenan automáticamente al copiar estas carpetas.

Por tanto:

* Si se utiliza la misma base de datos de ESCAPP, las prácticas pueden asociarse a las salas existentes.
* Si se utiliza una base de datos nueva, es necesario crear o importar las salas, preguntas y soluciones.
* No se incluye una copia completa de la base de datos ni información de usuarios.

---

## 2. Estructura del proyecto

```text
.
├── common-images/
│   ├── hx/
│   ├── kx/
│   ├── rx/
│   └── sx/
│
├── ipsec/
│   ├── alumno/
│   ├── guacamole-workstation/
│   ├── profesor/
│   └── scenario/
│
├── tls/
│   ├── alumno/
│   ├── guacamole-workstation/
│   ├── profesor/
│   └── scenario/
│
├── wifi/
│   ├── alumno/
│   ├── guacamole-workstation/
│   └── profesor/legacy/
│
├── bgp/
│   ├── configs/
│   ├── guacamole-workstation/
│   ├── profesor/
│   └── servers/
│
├── build-common-images.ps1
├── referencias-despliegue.txt
├── .gitattributes
├── .gitignore
└── README.md
```

### Directorios principales

* `common-images`: imágenes compartidas por IPsec y TLS.
* `scenario`: escenario de red y scripts de despliegue.
* `guacamole-workstation`: estación gráfica accesible mediante VNC.
* `alumno`: archivos visibles o modificables por el alumno.
* `profesor`: scripts de control, ataque, defensa o restauración.
* `legacy`: versiones anteriores conservadas únicamente como referencia.

Las carpetas `legacy` no forman parte del procedimiento de despliegue final.

---

## 3. Requisitos

El entorno se ha validado utilizando Windows y Docker Desktop.

Se necesita:

* Windows 10 u 11.
* Docker Desktop configurado para contenedores Linux.
* Docker Compose.
* Docker Swarm.
* PowerShell.
* Git.
* Un navegador web.
* Apache Guacamole, opcionalmente, para acceder a las estaciones desde el navegador.
* CappTheFlag/ESCAPP, opcionalmente, para presentar los ejercicios como salas de escape.

Docker Desktop debe estar iniciado antes de ejecutar los comandos.

---

## 4. Clonar el repositorio

```powershell
git clone https://github.com/Kboualouan/TFG-MigracionPracticasCiberUPM.git
cd TFG-MigracionPracticasCiberUPM
```

En los ejemplos siguientes se supone que la terminal se encuentra en la raíz del repositorio.

---

## 5. Preparar Docker Swarm

IPsec y TLS utilizan Docker Swarm.

Comprobar el estado de Swarm:

```powershell
docker info --format "{{.Swarm.LocalNodeState}}"
```

Si el resultado no es `active`, inicializarlo:

```powershell
docker swarm init
```

En una instalación local de Docker Desktop solo se necesita un nodo manager.

---

## 6. Construir las imágenes comunes

IPsec y TLS utilizan las imágenes:

* `tfg-hx:latest`
* `tfg-kx:latest`
* `tfg-rx:latest`
* `tfg-sx:latest`

Construirlas desde la raíz del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-common-images.ps1
```

Comprobar las imágenes:

```powershell
docker images
```

Este paso debe realizarse antes de desplegar IPsec o TLS.

---

# 7. Práctica IPsec

## 7.1. Desplegar el escenario

```powershell
cd .\ipsec\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
```

El script:

1. Comprueba que existan las imágenes comunes.
2. Elimina un despliegue anterior de `ipseclab`.
3. Despliega `stack.yml`.
4. Espera a que los servicios estén activos.
5. Obtiene las direcciones asignadas a los contenedores.
6. Configura las rutas entre HX, KX, RX y SX.
7. Limpia configuraciones IPsec anteriores.
8. Comprueba conectividad ICMP y HTTP.

Comprobar los servicios:

```powershell
docker service ls
```

Los servicios del laboratorio comienzan por:

```text
ipseclab_
```

## 7.2. Estación gráfica de IPsec

En otra terminal:

```powershell
cd .\ipsec\guacamole-workstation
docker compose up -d --build
```

Comprobar el contenedor y el puerto VNC publicado:

```powershell
docker compose ps
docker compose port ipsec-workstation 5901
```

Si el nombre del servicio mostrado por `docker compose ps` es distinto, utilizar ese nombre en el segundo comando.

## 7.3. Activar AH

Desde la raíz del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File .\ipsec\profesor\start-ah.ps1
```

## 7.4. Activar ESP

```powershell
powershell -ExecutionPolicy Bypass -File .\ipsec\profesor\start-esp.ps1
```

## 7.5. Detener IPsec

```powershell
powershell -ExecutionPolicy Bypass -File .\ipsec\profesor\stop-ipsec.ps1
```

Para eliminar completamente el escenario:

```powershell
docker stack rm ipseclab
```

## 7.6. Validación básica

Comprobar los servicios:

```powershell
docker service ls
```

Localizar los contenedores:

```powershell
docker ps --filter "name=ipseclab_"
```

El escenario permite estudiar, entre otros aspectos:

* tráfico HTTP sin protección;
* encaminamiento entre redes;
* manipulación y observación de tráfico;
* IP spoofing;
* funcionamiento de AH;
* funcionamiento de ESP;
* captura y análisis de tráfico IPsec.

---

# 8. Práctica SSL/TLS

## 8.1. Desplegar el escenario

```powershell
cd .\tls\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
```

El script:

1. Comprueba que existan las imágenes comunes.
2. Elimina un despliegue anterior de `tlslab`.
3. Despliega `stack.yml`.
4. Configura las rutas entre HX, KX, RX y SX.
5. Añade `www.practicamucs.com` al fichero de nombres de HX.
6. Limpia las reglas anteriores de KX.
7. Comprueba ICMP y HTTP.

Comprobar los servicios:

```powershell
docker service ls
```

Los servicios del laboratorio comienzan por:

```text
tlslab_
```

## 8.2. Estación gráfica de TLS

En otra terminal:

```powershell
cd .\tls\guacamole-workstation
docker compose up -d --build
```

Comprobar el contenedor y el puerto VNC:

```powershell
docker compose ps
```

El puerto publicado también puede consultarse con:

```powershell
docker compose port tls-workstation 5901
```

Si el nombre del servicio es distinto, utilizar el que aparezca en `docker compose ps`.

## 8.3. Activar el ataque MITM

Desde la raíz del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File .\tls\profesor\start-mitm.ps1
```

## 8.4. Detener el ataque MITM

```powershell
powershell -ExecutionPolicy Bypass -File .\tls\profesor\stop-mitm.ps1
```

## 8.5. Activar autenticación mutua TLS

```powershell
powershell -ExecutionPolicy Bypass -File .\tls\profesor\enable-mtls.ps1
```

Los certificados generados durante la ejecución se almacenan en:

```text
tls/profesor/certs/
```

El repositorio conserva únicamente `.gitkeep`; los certificados generados localmente no deben subirse a Git.

## 8.6. Detener el escenario TLS

```powershell
cd .\tls\scenario
powershell -ExecutionPolicy Bypass -File .\stop-lab.ps1
```

## 8.7. Validación básica

Localizar los contenedores:

```powershell
docker ps --filter "name=tlslab_"
```

La práctica permite estudiar:

* HTTP en claro;
* establecimiento de conexiones HTTPS;
* certificados X.509;
* validación de identidades;
* ataques de intermediario;
* certificados falsificados;
* descifrado controlado mediante `sslsplit`;
* autenticación mutua TLS.

---

# 9. Práctica WiFi

La práctica WiFi está simulada porque un contenedor Docker normal no dispone de una interfaz inalámbrica física ni puede reproducir completamente el modo monitor y la captura de tramas IEEE 802.11.

La simulación mantiene los comandos y el flujo pedagógico de herramientas reales:

* `airmon-ng`
* `airodump-ng`
* `aireplay-ng`
* `aircrack-ng`

El alumno ejecuta estos comandos desde una estación gráfica, pero los resultados son generados de forma controlada y reproducible.

## 9.1. Desplegar la estación WiFi

```powershell
cd .\wifi\guacamole-workstation
docker compose up -d --build
```

La estación se publica mediante VNC en:

```text
localhost:5903
```

Comprobar el estado:

```powershell
docker compose ps
```

## 9.2. Archivos visibles para el alumno

El directorio:

```text
wifi/alumno/
```

se monta dentro de la estación como:

```text
/lab
```

El alumno puede acceder a:

```text
/lab/wifi/capturas
/lab/wifi/diccionarios
/lab/wifi/resultados
```

El diccionario utilizado por la práctica se encuentra en:

```text
/lab/wifi/diccionarios/diccionario_wifi.txt
```

## 9.3. Inicio de la actividad

Dentro de la estación:

```bash
airmon-ng start wlan1
airodump-ng wlan1mon
```

La simulación presenta dos redes:

* una red WEP;
* una red WPA2.

Los comandos permiten realizar el flujo de captura, desautenticación, inyección y ataque de diccionario siguiendo el guion docente.

## 9.4. Detener la estación

```powershell
cd .\wifi\guacamole-workstation
docker compose down
```

La carpeta:

```text
wifi/profesor/legacy/
```

contiene una implementación anterior y no se utiliza en el flujo final.

---

# 10. Práctica BGP

La práctica BGP representa un secuestro de prefijo mediante el anuncio de una ruta más específica.

La topología contiene:

* R-VÍCTIMA, AS 65010.
* R-TRANSIT, AS 65020.
* R-CLIENTE, AS 65030.
* R-ATACANTE, AS 65066.
* Un servidor legítimo.
* Un servidor falso.
* Un cliente de pruebas.
* Una estación gráfica accesible mediante VNC.

## 10.1. Desplegar BGP

```powershell
cd .\bgp
docker compose up -d --build
```

La estación BGP se publica mediante VNC en:

```text
localhost:5904
```

Esperar unos segundos para permitir que FRRouting levante las sesiones BGP.

## 10.2. Comprobar el estado inicial

```powershell
powershell -ExecutionPolicy Bypass -File .\profesor\check-base.ps1
```

El estado inicial correcto debe mostrar:

* los contenedores en ejecución;
* tres vecinos BGP en R-TRANSIT;
* la ruta legítima `10.10.0.0/24`;
* acceso al servidor legítimo.

La respuesta HTTP esperada contiene:

```text
SERVIDOR LEGÍTIMO
```

## 10.3. Restaurar el laboratorio

```powershell
powershell -ExecutionPolicy Bypass -File .\profesor\reset-lab.ps1
```

Este script recrea los contenedores y espera a que las sesiones BGP converjan.

## 10.4. Ataque de secuestro BGP

Desde R-ATACANTE:

```text
vtysh
configure terminal
router bgp 65066
address-family ipv4 unicast
network 10.10.0.10/32
end
```

Comprobar el anuncio:

```text
show ip bgp
```

Desde el cliente:

```bash
curl http://10.10.0.10
traceroute 10.10.0.10
```

Al anunciar `10.10.0.10/32`, el atacante publica una ruta más específica que el prefijo legítimo `10.10.0.0/24`.

La respuesta esperada durante el ataque contiene:

```text
SERVIDOR FALSO
```

## 10.5. Defensa mediante filtrado

Desde R-TRANSIT:

```text
vtysh
configure terminal

ip prefix-list BLOQUEAR-HIJACK seq 5 deny 10.10.0.10/32
ip prefix-list BLOQUEAR-HIJACK seq 10 permit 0.0.0.0/0 le 32

router bgp 65020
address-family ipv4 unicast
neighbor 10.0.26.6 prefix-list BLOQUEAR-HIJACK in
end

clear ip bgp 10.0.26.6 soft in
```

Comprobar la tabla:

```text
show ip bgp
```

La ruta maliciosa `10.10.0.10/32` debe desaparecer.

Desde el cliente:

```bash
curl http://10.10.0.10
traceroute 10.10.0.10
```

La respuesta debe volver a contener:

```text
SERVIDOR LEGÍTIMO
```

## 10.6. Detener BGP

```powershell
cd .\bgp
docker compose down
```

---

# 11. Integración con Apache Guacamole

Las estaciones de trabajo exponen un servidor VNC.

Puertos confirmados en el repositorio:

| Práctica | Dirección VNC    |
| -------- | ---------------- |
| WiFi     | `localhost:5903` |
| BGP      | `localhost:5904` |

Para IPsec y TLS, consultar el puerto publicado en sus respectivos ficheros `docker-compose.yml` o ejecutar:

```powershell
docker compose ps
```

En Apache Guacamole debe crearse una conexión de tipo VNC para cada estación.

Configuración habitual:

```text
Protocolo: VNC
Hostname: host.docker.internal
Puerto: puerto publicado por Docker Compose
```

Si Guacamole se ejecuta directamente en el host y no dentro de Docker, puede utilizarse:

```text
Hostname: localhost
```

Si Guacamole está desplegado en contenedores, `localhost` haría referencia al propio contenedor de Guacamole. En ese caso debe utilizarse `host.docker.internal` o una red Docker compartida.

Las credenciales VNC, si son necesarias, deben coincidir con las configuradas en el Dockerfile o script de inicio de cada estación.

---

# 12. Integración con CappTheFlag/ESCAPP

CappTheFlag/ESCAPP se utiliza como capa docente para:

* presentar el guion de las prácticas;
* organizar las salas;
* definir flags y preguntas;
* comprobar respuestas;
* asignar puntuaciones.

Este repositorio no incluye una instalación completa de CappTheFlag ni una copia completa de su base de datos.

Para integrar una práctica:

1. Desplegar el escenario correspondiente.
2. Desplegar su estación gráfica.
3. Crear la conexión VNC en Guacamole.
4. Crear o importar la sala en ESCAPP.
5. Asociar el guion, las flags, las soluciones y la puntuación.
6. Enlazar el acceso a Guacamole desde la plataforma docente.

La copia de las carpetas del repositorio no crea automáticamente las preguntas ni las soluciones en la base de datos.

---

# 13. Comandos de diagnóstico

## Contenedores activos

```powershell
docker ps
```

## Servicios Swarm

```powershell
docker service ls
```

## Stacks desplegados

```powershell
docker stack ls
```

## Redes Docker

```powershell
docker network ls
```

## Registros de un contenedor

```powershell
docker logs NOMBRE_CONTENEDOR
```

## Ver configuración de Docker Compose

```powershell
docker compose config
```

## Comprobar los puertos publicados

```powershell
docker compose ps
```

---

# 14. Posibles conflictos de red

BGP utiliza redes bridge con direccionamiento fijo:

```text
10.0.12.0/24
10.0.23.0/24
10.0.26.0/24
172.16.10.0/24
172.16.30.0/24
172.16.66.0/24
```

IPsec utiliza:

```text
10.20.1.0/24
10.20.2.0/24
```

TLS utiliza:

```text
10.10.1.0/24
10.10.2.0/24
```

Si Docker muestra:

```text
Pool overlaps with other one on this address space
```

debe comprobarse qué red existente utiliza la misma subred:

```powershell
docker network ls --format "{{.Name}}" | ForEach-Object {
    $nombre = $_
    docker network inspect $nombre --format "$nombre -> {{range .IPAM.Config}}{{.Subnet}} {{end}}" 2>$null
}
```

No deben borrarse redes de otras prácticas activas.

Para eliminar una versión anterior de BGP desplegada con el nombre de proyecto `bgp-lab`:

```powershell
docker compose -p bgp-lab down
```

---

# 15. PowerShell y políticas de ejecución

Si Windows bloquea un script con el mensaje:

```text
La ejecución de scripts está deshabilitada en este sistema
```

puede ejecutarse de forma puntual con:

```powershell
powershell -ExecutionPolicy Bypass -File .\ruta\script.ps1
```

También puede habilitarse únicamente para la terminal actual:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

No es necesario modificar permanentemente la política del sistema.

---

# 16. Finales de línea

Los scripts que se ejecutan dentro de contenedores Linux deben conservar finales de línea LF.

El fichero `.gitattributes` configura los finales de línea de:

* scripts de shell;
* Dockerfiles;
* ficheros YAML;
* simuladores WiFi;
* configuraciones BGP;
* entrypoints de Guacamole.

Esto evita errores como:

```text
exec format error
```

---

# 17. Orden recomendado de despliegue completo

Desde la raíz del repositorio:

## 1. Preparar Docker

```powershell
docker swarm init
```

Omitir este comando si Swarm ya está activo.

## 2. Construir imágenes comunes

```powershell
powershell -ExecutionPolicy Bypass -File .\build-common-images.ps1
```

## 3. Desplegar IPsec

```powershell
cd .\ipsec\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
cd ..\..
```

## 4. Desplegar la estación IPsec

```powershell
cd .\ipsec\guacamole-workstation
docker compose up -d --build
cd ..\..
```

## 5. Desplegar TLS

```powershell
cd .\tls\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
cd ..\..
```

## 6. Desplegar la estación TLS

```powershell
cd .\tls\guacamole-workstation
docker compose up -d --build
cd ..\..
```

## 7. Desplegar WiFi

```powershell
cd .\wifi\guacamole-workstation
docker compose up -d --build
cd ..\..
```

## 8. Desplegar BGP

```powershell
cd .\bgp
docker compose up -d --build
cd ..
```

## 9. Comprobar el entorno

```powershell
docker ps
docker service ls
docker stack ls
```

## 10. Configurar Guacamole

Crear una conexión VNC para cada estación utilizando los puertos publicados por Docker.

## 11. Configurar ESCAPP

Crear o importar las salas, preguntas, soluciones y puntuaciones correspondientes.

---

# 18. Consideraciones sobre Docker Compose

No se recomienda ejecutar indiscriminadamente:

```powershell
docker compose down --remove-orphans
```

si varias estaciones se han desplegado con el mismo nombre de proyecto Compose, ya que podría detener contenedores que pertenecen a otra práctica.

Es preferible ejecutar los comandos desde la carpeta concreta de cada práctica y evitar `--remove-orphans` salvo que se haya comprobado qué recursos serán eliminados.

---

# 19. Estado de validación

Los siguientes flujos han sido comprobados:

## IPsec

* Despliegue en Docker Swarm.
* Conectividad HX–SX.
* Captura de HTTP en claro.
* AH.
* ESP.
* Observación del tráfico desde KX.
* Acceso mediante estación gráfica.

## TLS

* Despliegue en Docker Swarm.
* HTTP.
* HTTPS.
* Ataque MITM.
* Certificado falsificado.
* Descifrado controlado.
* Autenticación mutua TLS.
* Acceso mediante estación gráfica.

## WiFi

* Acceso desde la estación gráfica.
* Activación simulada del modo monitor.
* Descubrimiento de redes.
* Flujo WEP.
* Flujo WPA.
* Ataque de diccionario.
* Generación controlada de capturas.

## BGP

* Estado inicial legítimo.
* Sesiones BGP.
* Anuncio malicioso de un prefijo `/32`.
* Desvío al servidor falso.
* Filtrado mediante `prefix-list`.
* Recuperación del servidor legítimo.
* Acceso mediante estación gráfica.

---

## Autoría

Trabajo realizado en el contexto del Grado en Ingeniería de Tecnologías y Servicios de Telecomunicación de la Universidad Politécnica de Madrid.

