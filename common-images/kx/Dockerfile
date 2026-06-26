FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    iproute2 \
    iputils-ping \
    net-tools \
    iptables \
    openssl \
    tcpdump \
    tshark \
    dsniff \
    sslsplit \
    curl \
    nano \
    && apt clean

# Crear estructura para ataque MITM
RUN mkdir -p /root/mitm/logdir \
    /root/mitm/connections

# Crear CA falsa para sslsplit
RUN openssl genrsa -out /root/mitm/certauth.key 4096 && \
    openssl req -new -x509 \
    -days 365 \
    -key /root/mitm/certauth.key \
    -out /root/mitm/ca.crt \
    -subj "/C=ES/ST=Madrid/L=Madrid/O=Attacker/OU=MITM/CN=Fake-CA"

CMD ["/bin/sh", "-c", "sleep infinity"]