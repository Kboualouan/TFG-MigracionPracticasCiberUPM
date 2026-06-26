FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    curl \
    iproute2 \
    iputils-ping \
    net-tools \
    strongswan \
    tcpdump \
    nano \
    && apt clean

CMD ["/bin/sh", "-c", "sleep infinity"]