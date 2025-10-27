# Use Debian as the base image
FROM debian:latest

# Install dependencies: Nginx, OpenSSH, curl (for Bun installation)
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

ARG USERNAME=me
ARG USERPASS=secret
RUN useradd -m -s /bin/bash $USERNAME \
    && echo "$USERNAME:$USERPASS" | chpasswd

CMD ["sh"]
