# Use Debian as the base image
FROM debian:latest

# Update package list and install Nginx and OpenSSH server
RUN apt-get update && apt-get install -y \
    nginx \
    openssh-server \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user for SSH
ARG USERNAME=me
ARG USERPASS=secret
RUN useradd -m -s /bin/bash $USERNAME \
    && echo "$USERNAME:$USERPASS" | chpasswd

# Configure OpenSSH
RUN mkdir /var/run/sshd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Copy a simple Nginx configuration (optional, for testing)
COPY index.html /var/www/html/index.html

# Expose ports for Nginx (80) and SSH (22)
EXPOSE 80 22

# Start both Nginx and SSH services
CMD service nginx start && /usr/sbin/sshd -D
