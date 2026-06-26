FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-terminal \
    x11vnc \
    xvfb \
    dbus-x11 \
    sudo \
    curl \
    openssl \ 
    nano \
    vim \
    iproute2 \
    iputils-ping \
    net-tools \
    tcpdump \
    dnsutils \
    docker.io \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /root/.vnc /lab /root/Desktop

RUN echo '#!/bin/bash\n\
export DISPLAY=:1\n\
Xvfb :1 -screen 0 1280x800x24 &\n\
sleep 2\n\
startxfce4 &\n\
sleep 3\n\
x11vnc -display :1 -forever -shared -rfbport 5901 -passwd tls\n\
' > /start-vnc.sh && chmod +x /start-vnc.sh

RUN echo '[Desktop Entry]\n\
Version=1.0\n\
Type=Application\n\
Name=Terminal TLS Lab\n\
Comment=Abrir terminal para la practica TLS\n\
Exec=xfce4-terminal --working-directory=/lab\n\
Icon=utilities-terminal\n\
Terminal=false\n\
Categories=System;\n\
' > /root/Desktop/Terminal-TLS.desktop && chmod +x /root/Desktop/Terminal-TLS.desktop

WORKDIR /lab

CMD ["/start-vnc.sh"]