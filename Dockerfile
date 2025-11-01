FROM haoli1/freediameter:latest

RUN apt-get update && apt-get install -y curl iputils-ping bash

# Create directory for configuration files
RUN mkdir -p /conf

RUN openssl req -new -batch -x509 -days 3650 -nodes     \
    -newkey rsa:2048 -out /etc/freeDiameter/cert1.pem -keyout /etc/freeDiameter/privkey1.pem \
    -subj /CN=peer1.left.side && \
    openssl req -new -batch -x509 -days 3650 -nodes     \
    -newkey rsa:2048 -out /etc/freeDiameter/cert2.pem -keyout /etc/freeDiameter/privkey2.pem \
    -subj /CN=peer2.right.side && \
    openssl dhparam -out /etc/freeDiameter/dh.pem 2048

# Copy all configuration files to the image
COPY conf/* /conf/

# Add entrypoint script
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Set entrypoint
ENTRYPOINT ["/entrypoint.sh"]
