FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-terminal \
    x11vnc \
    xvfb \
    dbus-x11 \
    sudo \
    nano \
    vim \
    curl \
    wget \
    iproute2 \
    iputils-ping \
    net-tools \
    tcpdump \
    docker.io \
    aircrack-ng \
    hcxtools \
    hashcat \
    john \
    tshark \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /root/.vnc /lab /root/Desktop

# Al abrir una terminal normal, entrar automaticamente en /lab
RUN echo 'cd /lab' >> /root/.bashrc

# Script de arranque VNC + escritorio + terminal ya abierta en /lab
RUN echo '#!/bin/bash\n\
export DISPLAY=:1\n\
Xvfb :1 -screen 0 1280x800x24 &\n\
sleep 2\n\
startxfce4 &\n\
sleep 4\n\
xfce4-terminal --working-directory=/lab &\n\
sleep 2\n\
x11vnc -display :1 -forever -shared -rfbport 5901 -passwd wifi\n\
' > /start-vnc.sh && chmod +x /start-vnc.sh

# Acceso directo en el escritorio para abrir otra terminal en /lab
RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=Terminal WiFi Lab\n\
Comment=Abrir terminal para la practica WiFi\n\
Exec=xfce4-terminal --working-directory=/lab\n\
Icon=utilities-terminal\n\
Terminal=false\n\
Categories=System;\n\
' > /root/Desktop/Terminal-WiFi.desktop && chmod +x /root/Desktop/Terminal-WiFi.desktop

# Instalar herramientas WiFi simuladas
COPY simulador/airmon-ng /usr/local/bin/airmon-ng
COPY simulador/airodump-ng /usr/local/bin/airodump-ng
COPY simulador/aireplay-ng /usr/local/bin/aireplay-ng
COPY simulador/aircrack-ng /usr/local/bin/aircrack-ng

RUN chmod +x \
    /usr/local/bin/airmon-ng \
    /usr/local/bin/airodump-ng \
    /usr/local/bin/aireplay-ng \
    /usr/local/bin/aircrack-ng

WORKDIR /lab

CMD ["/start-vnc.sh"]