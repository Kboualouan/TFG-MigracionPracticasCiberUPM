FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    iproute2 \
    iputils-ping \
    net-tools \
    iptables \
    tcpdump \
    nano \
    curl \
    && apt clean

CMD ["/bin/sh", "-c", "sleep infinity"]