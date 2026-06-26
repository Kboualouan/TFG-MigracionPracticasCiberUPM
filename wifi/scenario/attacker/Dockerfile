FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    aircrack-ng \
    hcxtools \
    hashcat \
    john \
    tcpdump \
    tshark \
    iw \
    wireless-tools \
    net-tools \
    iproute2 \
    iputils-ping \
    curl \
    vim \
    nano \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /root

RUN mkdir -p /captures /scripts

CMD ["sleep", "infinity"]