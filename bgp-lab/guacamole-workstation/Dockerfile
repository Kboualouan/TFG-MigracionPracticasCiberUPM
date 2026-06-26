FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV USER=root
ENV HOME=/root
ENV DISPLAY=:1

RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-terminal \
    tigervnc-standalone-server \
    tigervnc-common \
    dbus-x11 \
    x11-xserver-utils \
    docker.io \
    curl \
    iproute2 \
    iputils-ping \
    traceroute \
    tcpdump \
    nano \
    openssh-client \
    sudo \
    procps \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /root/.vnc \
    /root/Desktop \
    /lab/bgp \
    /usr/local/bin

COPY start-vnc.sh /usr/local/bin/start-vnc.sh
COPY entrypoints/ /usr/local/bin/
RUN sed -i 's/\r$//' /usr/local/bin/start-vnc.sh \
    /usr/local/bin/r-victima \
    /usr/local/bin/r-transit \
    /usr/local/bin/r-cliente \
    /usr/local/bin/r-atacante \
    /usr/local/bin/cliente-bgp \
    /usr/local/bin/estado-bgp

RUN chmod +x /usr/local/bin/start-vnc.sh \
    /usr/local/bin/r-victima \
    /usr/local/bin/r-transit \
    /usr/local/bin/r-cliente \
    /usr/local/bin/r-atacante \
    /usr/local/bin/cliente-bgp \
    /usr/local/bin/estado-bgp

COPY desktop/ /root/Desktop/

RUN chmod +x /root/Desktop/*.desktop

RUN echo 'cd /lab/bgp' >> /root/.bashrc

EXPOSE 5901

CMD ["/usr/local/bin/start-vnc.sh"]