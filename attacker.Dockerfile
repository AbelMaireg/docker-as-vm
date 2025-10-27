# Use Debian as the base image
FROM debian:latest

# Install dependencies: curl and nmap installation
RUN apt-get update && apt-get install -y \
    curl nmap iproute2 tcpdump \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /home/me/

ARG USERNAME=me
ARG USERPASS=secret
RUN useradd -m -s /bin/bash $USERNAME \
    && echo "$USERNAME:$USERPASS" | chpasswd
