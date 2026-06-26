FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt update && apt install -y \
    apache2 \
    openssl \
    curl \
    iproute2 \
    iputils-ping \
    net-tools \
    strongswan \
    tcpdump \
    nano \
    && apt clean

RUN echo "ServerName www.practicamucs.com" >> /etc/apache2/apache2.conf

RUN echo "<h1>Practica TLS/IPSec Docker Swarm</h1>" > /var/www/html/index.html
COPY login.html /var/www/html/login.html
# Crear estructura de CA propia
RUN mkdir -p /root/sslca/certs \
    /root/sslca/private \
    /root/sslca/newcerts && \
    echo "1000" > /root/sslca/serial && \
    touch /root/sslca/index.txt

# Crear CA propia
RUN openssl req -new -x509 \
    -days 365 \
    -newkey rsa:2048 \
    -keyout /root/sslca/private/cakey.pem \
    -out /root/sslca/cacert.pem \
    -nodes \
    -subj "/C=ES/ST=Madrid/L=Madrid/O=UPM/OU=TFG/CN=CA-Practica-MUCS"

# Crear clave y CSR del servidor
RUN openssl req -new \
    -newkey rsa:2048 \
    -nodes \
    -keyout /root/sslca/private/servidor.key \
    -out /root/sslca/servidor.csr \
    -subj "/C=ES/ST=Madrid/L=Madrid/O=UPM/OU=TFG/CN=www.practicamucs.com"

# Extensiones del certificado del servidor
RUN echo "subjectAltName = DNS:www.practicamucs.com" > /root/sslca/servidor_ext.cnf && \
    echo "extendedKeyUsage = serverAuth" >> /root/sslca/servidor_ext.cnf

# Firmar certificado del servidor con la CA
RUN openssl x509 -req \
    -in /root/sslca/servidor.csr \
    -CA /root/sslca/cacert.pem \
    -CAkey /root/sslca/private/cakey.pem \
    -CAcreateserial \
    -out /root/sslca/certs/servidor.crt \
    -days 365 \
    -extfile /root/sslca/servidor_ext.cnf

# Copiar certificado y clave a rutas usadas por Apache
RUN cp /root/sslca/certs/servidor.crt /etc/ssl/certs/servidor-ca.crt && \
    cp /root/sslca/private/servidor.key /etc/ssl/private/servidor-ca.key

# Activar SSL en Apache
RUN a2enmod ssl && \
    a2ensite default-ssl

# Configurar Apache para usar el certificado firmado por la CA propia
RUN sed -i 's|SSLCertificateFile.*|SSLCertificateFile /etc/ssl/certs/servidor-ca.crt|' /etc/apache2/sites-available/default-ssl.conf && \
    sed -i 's|SSLCertificateKeyFile.*|SSLCertificateKeyFile /etc/ssl/private/servidor-ca.key|' /etc/apache2/sites-available/default-ssl.conf

EXPOSE 80 443

CMD ["/bin/sh", "-c", "apache2ctl -DFOREGROUND"]