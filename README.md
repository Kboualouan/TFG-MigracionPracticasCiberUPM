# TFG — Prácticas de ciberseguridad virtualizadas

Repositorio desarrollado como parte del Trabajo Fin de Grado:

**«Diseño y desarrollo de prácticas de ciberseguridad virtualizadas para entornos docentes»**

El proyecto adapta prácticas docentes de ciberseguridad originalmente basadas en máquinas virtuales a una infraestructura reproducible mediante contenedores Docker.

Se incluyen cuatro laboratorios:

* IPsec
* SSL/TLS
* WiFi
* BGP

Los escenarios IPsec y TLS se despliegan mediante Docker Swarm. Las estaciones gráficas, el laboratorio WiFi y el laboratorio BGP utilizan Docker Compose.

---

## 1. Estructura del repositorio

```text
.
├── common-images/             Imágenes compartidas por IPsec y TLS
├── ipsec/                     Laboratorio IPsec
├── tls/                       Laboratorio SSL/TLS
├── wifi/                      Laboratorio WiFi simulado
├── bgp/                       Laboratorio de seguridad BGP
├── build-common-images.ps1    Construcción de imágenes comunes
├── referencias-despliegue.txt
├── .gitattributes
├── .gitignore
└── README.md
```

Dentro de cada práctica pueden encontrarse los siguientes directorios:

* `scenario`: definición y despliegue del escenario.
* `guacamole-workstation`: estación gráfica accesible mediante VNC.
* `alumno`: archivos disponibles para el estudiante.
* `profesor`: scripts de control, inicialización o restauración.
* `legacy`: versiones anteriores conservadas como referencia.

Las carpetas `legacy` no forman parte del despliegue final.

---

## 2. Requisitos

El entorno se ha validado sobre Windows con Docker Desktop.

Se necesita:

* Windows 10 u 11.
* Docker Desktop con contenedores Linux.
* Docker Compose.
* Docker Swarm.
* PowerShell.
* Git.
* Un navegador web.
* Apache Guacamole, para acceder a las estaciones mediante navegador.
* CappTheFlag/ESCAPP, para integrar los laboratorios en la plataforma docente.

Docker Desktop debe estar iniciado antes de ejecutar los comandos.

---

## 3. Clonar el repositorio

```powershell
git clone https://github.com/Kboualouan/TFG-MigracionPracticasCiberUPM.git
cd TFG-MigracionPracticasCiberUPM
```

Los comandos siguientes se ejecutan desde la raíz del repositorio, salvo que se indique lo contrario.

---

## 4. Preparar Docker Swarm

IPsec y TLS requieren Docker Swarm.

Comprobar su estado:

```powershell
docker info --format "{{.Swarm.LocalNodeState}}"
```

Si no está activo:

```powershell
docker swarm init
```

En Docker Desktop es suficiente con un único nodo manager.

---

## 5. Construir las imágenes comunes

IPsec y TLS comparten las imágenes de los equipos HX, KX, RX y SX.

Construirlas desde la raíz del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File .\build-common-images.ps1
```

Comprobar que se han creado:

```powershell
docker images
```

Deben aparecer las siguientes imágenes:

```text
tfg-hx:latest
tfg-kx:latest
tfg-rx:latest
tfg-sx:latest
```

Este paso debe realizarse antes de desplegar IPsec o TLS.

---

# 6. Laboratorio IPsec

## 6.1. Desplegar el escenario

```powershell
cd .\ipsec\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
```

El script despliega el stack `ipseclab`, configura las rutas del escenario y realiza las comprobaciones iniciales.

Comprobar el estado:

```powershell
docker service ls
docker ps --filter "name=ipseclab_"
```

## 6.2. Desplegar la estación gráfica

En otra terminal:

```powershell
cd .\ipsec\guacamole-workstation
docker compose up -d --build
```

Consultar el estado y el puerto VNC publicado:

```powershell
docker compose ps
```

## 6.3. Scripts del profesor

Desde la raíz del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File .\ipsec\profesor\start-ah.ps1
powershell -ExecutionPolicy Bypass -File .\ipsec\profesor\start-esp.ps1
powershell -ExecutionPolicy Bypass -File .\ipsec\profesor\stop-ipsec.ps1
```

Estos scripts permiten controlar las fases de la práctica sin modificar manualmente el escenario base.

## 6.4. Detener el escenario

```powershell
docker stack rm ipseclab
```

Para detener también la estación gráfica:

```powershell
cd .\ipsec\guacamole-workstation
docker compose down
```

---

# 7. Laboratorio SSL/TLS

## 7.1. Desplegar el escenario

```powershell
cd .\tls\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
```

El script despliega el stack `tlslab`, configura las rutas, prepara la resolución de `www.practicamucs.com` y comprueba la conectividad inicial.

Comprobar el estado:

```powershell
docker service ls
docker ps --filter "name=tlslab_"
```

## 7.2. Desplegar la estación gráfica

En otra terminal:

```powershell
cd .\tls\guacamole-workstation
docker compose up -d --build
```

Consultar el estado y el puerto VNC:

```powershell
docker compose ps
```

## 7.3. Scripts del profesor

Desde la raíz del repositorio:

```powershell
powershell -ExecutionPolicy Bypass -File .\tls\profesor\start-mitm.ps1
powershell -ExecutionPolicy Bypass -File .\tls\profesor\stop-mitm.ps1
powershell -ExecutionPolicy Bypass -File .\tls\profesor\enable-mtls.ps1
```

Los certificados generados durante la ejecución se almacenan localmente en:

```text
tls/profesor/certs/
```

Estos certificados no se incluyen en el repositorio.

## 7.4. Detener el escenario

```powershell
cd .\tls\scenario
powershell -ExecutionPolicy Bypass -File .\stop-lab.ps1
```

Para detener la estación gráfica:

```powershell
cd .\tls\guacamole-workstation
docker compose down
```

---

# 8. Laboratorio WiFi

La práctica WiFi utiliza una simulación controlada, ya que un contenedor Docker estándar no dispone de una interfaz inalámbrica física ni puede reproducir completamente el modo monitor de una tarjeta WiFi.

La estación mantiene el flujo docente y los comandos habituales de las herramientas:

```text
airmon-ng
airodump-ng
aireplay-ng
aircrack-ng
```

## 8.1. Desplegar la estación

```powershell
cd .\wifi\guacamole-workstation
docker compose up -d --build
```

La estación publica VNC en:

```text
localhost:5903
```

Comprobar el estado:

```powershell
docker compose ps
```

## 8.2. Directorio del alumno

La carpeta:

```text
wifi/alumno/
```

se monta dentro de la estación como:

```text
/lab
```

El alumno dispone de los siguientes directorios:

```text
/lab/wifi/capturas
/lab/wifi/diccionarios
/lab/wifi/resultados
```

El diccionario de la práctica se encuentra en:

```text
/lab/wifi/diccionarios/diccionario_wifi.txt
```

## 8.3. Detener la estación

```powershell
cd .\wifi\guacamole-workstation
docker compose down
```

---

# 9. Laboratorio BGP

La práctica BGP representa un escenario de secuestro de prefijos mediante varios sistemas autónomos.

La topología incluye:

* R-VÍCTIMA
* R-TRANSIT
* R-CLIENTE
* R-ATACANTE
* Servidor legítimo
* Servidor alternativo
* Cliente de pruebas
* Estación gráfica

## 9.1. Desplegar el escenario

```powershell
cd .\bgp
docker compose up -d --build
```

La estación gráfica publica VNC en:

```text
localhost:5904
```

Comprobar el estado:

```powershell
docker compose ps
```

## 9.2. Comprobar el estado inicial

```powershell
powershell -ExecutionPolicy Bypass -File .\profesor\check-base.ps1
```

El script muestra:

* contenedores activos;
* sesiones BGP;
* tabla de rutas del cliente;
* servidor alcanzado desde el escenario.

## 9.3. Restaurar el laboratorio

```powershell
powershell -ExecutionPolicy Bypass -File .\profesor\reset-lab.ps1
```

Este script recrea el escenario y espera a que las sesiones BGP vuelvan a converger.

## 9.4. Detener el escenario

```powershell
cd .\bgp
docker compose down
```

---

# 10. Integración con Apache Guacamole

Las estaciones de trabajo exponen un servicio VNC y pueden integrarse en Apache Guacamole para permitir el acceso desde el navegador.

El puerto publicado por cada estación puede consultarse desde la carpeta correspondiente mediante:

```powershell
docker compose ps
```

También puede obtenerse de forma explícita con:

```powershell
docker compose port NOMBRE_DEL_SERVICIO 5901
```

En Guacamole debe crearse una conexión de tipo VNC para cada estación.

Cuando Guacamole se ejecuta dentro de Docker, una configuración habitual es:

```text
Protocolo: VNC
Hostname: host.docker.internal
Puerto: puerto publicado por Docker Compose
```

Cuando Guacamole se ejecuta directamente en el equipo anfitrión, puede utilizarse:

```text
Hostname: localhost
```

Las credenciales VNC deben coincidir con las configuradas en la estación correspondiente.


---

# 11. Integración con CappTheFlag/ESCAPP

CappTheFlag/ESCAPP se utiliza como capa docente para:

* presentar el guion de las prácticas;
* organizar las salas;
* definir preguntas y flags;
* comprobar respuestas;
* asignar puntuaciones;
* enlazar el acceso a las estaciones de Guacamole.

Este repositorio contiene los escenarios, imágenes, scripts y estaciones desarrollados para las prácticas, pero no incluye una instalación completa de CappTheFlag ni una copia completa de su base de datos.

Las salas, preguntas, flags, soluciones, puntuaciones y modificaciones realizadas en ESCAPP forman parte del trabajo desarrollado, pero no se generan automáticamente al clonar este repositorio.

Existen dos posibilidades:

* Conservar la misma base de datos de ESCAPP y asociar los escenarios a las salas existentes.
* Utilizar una base de datos nueva y crear o importar las salas y preguntas necesarias.

No se incluye información de usuarios ni una copia completa de la base de datos.

---

# 12. Orden recomendado de despliegue

## 1. Iniciar Docker Desktop

Comprobar que Docker responde:

```powershell
docker version
```

## 2. Activar Docker Swarm

```powershell
docker swarm init
```

Este comando puede omitirse si Swarm ya está activo.

## 3. Construir las imágenes comunes

```powershell
powershell -ExecutionPolicy Bypass -File .\build-common-images.ps1
```

## 4. Desplegar IPsec

```powershell
cd .\ipsec\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
cd ..\..
```

## 5. Desplegar la estación IPsec

```powershell
cd .\ipsec\guacamole-workstation
docker compose up -d --build
cd ..\..
```

## 6. Desplegar TLS

```powershell
cd .\tls\scenario
powershell -ExecutionPolicy Bypass -File .\deploy-lab.ps1
cd ..\..
```

## 7. Desplegar la estación TLS

```powershell
cd .\tls\guacamole-workstation
docker compose up -d --build
cd ..\..
```

## 8. Desplegar WiFi

```powershell
cd .\wifi\guacamole-workstation
docker compose up -d --build
cd ..\..
```

## 9. Desplegar BGP

```powershell
cd .\bgp
docker compose up -d --build
cd ..
```

## 10. Comprobar el entorno

```powershell
docker ps
docker service ls
docker stack ls
```

## 11. Configurar Guacamole

Crear una conexión VNC para cada estación utilizando los puertos publicados.

## 12. Configurar CappTheFlag/ESCAPP

Crear o importar las salas, preguntas, flags, soluciones y puntuaciones asociadas a cada práctica.

---

# 13. Comandos útiles

Contenedores activos:

```powershell
docker ps
```

Servicios de Docker Swarm:

```powershell
docker service ls
```

Stacks desplegados:

```powershell
docker stack ls
```

Redes Docker:

```powershell
docker network ls
```

Registros de un contenedor:

```powershell
docker logs NOMBRE_CONTENEDOR
```

Estado de un proyecto Docker Compose:

```powershell
docker compose ps
```

Validar un fichero Compose:

```powershell
docker compose config
```

---

# 14. Consideraciones finales

* Los scripts de PowerShell pueden ejecutarse de forma puntual con `-ExecutionPolicy Bypass`.
* Los archivos ejecutados dentro de contenedores Linux conservan finales de línea LF mediante `.gitattributes`.
* Las carpetas `legacy` se mantienen únicamente como referencia histórica.
* Los certificados, capturas y resultados generados durante las prácticas no deben añadirse al repositorio.
* Cada práctica debe desplegarse desde su carpeta correspondiente.
* La infraestructura de Guacamole y CappTheFlag/ESCAPP debe estar disponible de forma externa.

---

## Autoría

Trabajo desarrollado en el contexto del Grado en Ingeniería de Tecnologías y Servicios de Telecomunicación de la Universidad Politécnica de Madrid.
