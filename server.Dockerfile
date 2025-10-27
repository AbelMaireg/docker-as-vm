# Use Debian as the base image
FROM debian:latest

# Install dependencies: Nginx, OpenSSH, curl (for Bun installation)
RUN apt-get update && apt-get install -y \
    nginx \
    openssh-server \
    curl \
    zip unzip \
    nmap \
    && rm -rf /var/lib/apt/lists/*

# Install Bun
RUN curl -fsSL https://bun.sh/install | bash
ENV PATH="/root/.bun/bin:$PATH"

# Set up working directory for the web app
WORKDIR /app

# Copy package.json and install dependencies
COPY . .
RUN bun install

# Create a non-root user for SSH
ARG USERNAME=me
ARG USERPASS=secret
RUN useradd -m -s /bin/bash $USERNAME \
    && echo "$USERNAME:$USERPASS" | chpasswd

# Configure OpenSSH
RUN mkdir /var/run/sshd
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Copy the custom HTML webpage to Nginx's default directory
COPY index.html /var/www/html/index.html

# Expose ports for Nginx (80), SSH (22), and Bun (3000, optional)
EXPOSE 80 22 3000

# Start Nginx, SSH, and Bun server
CMD service nginx start && bun run /app/index.ts & /usr/sbin/sshd -D
