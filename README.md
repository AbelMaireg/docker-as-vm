# 🧩 Docker Virtual Machine Setup for Computer Security Projects

This repository contains a **Docker-based virtual machine setup** designed for running **computer security experiments** — specifically tools like **Nmap** and **Wireshark** — inside an isolated and configurable environment.

The container emulates a small Debian-based virtual machine with:

* **Nginx** for hosting a simple web interface
* **OpenSSH** for remote access
* **Bun** for running lightweight server-side scripts
* Custom network configuration for controlled traffic analysis

---

## 🚀 Overview

The goal of this setup is to create a **virtualized lab environment** for experimenting with **network scanning and packet analysis** tools safely — without affecting the host system or external network.

Inside this environment, you can:

* Use **Nmap** to perform port scanning and service discovery.
* Capture and inspect packets with **Wireshark** from your host.
* Access the container remotely via **SSH**.
* Run a small **Bun web API** for testing HTTP requests and server responses.

---

## 🧱 Project Structure

```
.
├── compose.yml           # Docker Compose setup with custom bridge network
├── Dockerfile            # Defines the Debian-based "virtual machine"
├── index.html            # Default Nginx homepage
└── index.ts              # Bun web server for API testing
```

---

## ⚙️ Components Explained

### **1. Docker Network**

The container runs inside a custom **bridge network** called `web-net`:

```yaml
networks:
  web-net:
    driver: bridge
    ipam:
      config:
        - subnet: 172.18.0.0/16
          gateway: 172.18.0.1
```

The container has a **static IP (172.18.0.100)** so you can easily target it with Nmap or connect via SSH.

---

### **2. Dockerfile Highlights**

* Based on **Debian (latest)**
* Installs **Nginx**, **OpenSSH**, and **Bun** runtime
* Creates a user `me` with password `secret` for SSH access
* Serves both a static webpage and a Bun-based HTTP API

You can modify the username and password at build time:

```bash
docker compose build --build-arg USERNAME=myuser --build-arg USERPASS=mypass
```

---

### **3. Bun Web Server (`index.ts`)**

A minimal API built with [Bun](https://bun.sh/) runs on port **3000**.
It supports routes like:

* `GET /api/status` → returns `"OK"`
* `GET /users/:id` → returns `"Hello User <id>!"`
* `GET/POST /api/posts` → simple mock endpoint

This can be used to test network requests, responses, and latency with tools like **curl**, **Nmap**, or **Wireshark**.

---

### **4. Services Started in the Container**

When the container starts, it runs:

* **Nginx** on port **80**
* **SSH daemon** on port **22**
* **Bun server** on port **3000**

All services run concurrently via:

```bash
CMD service nginx start && bun run /app/index.ts & /usr/sbin/sshd -D
```

---

## 🐳 Getting Started

### **1. Clone the Repository**

```bash
git clone https://github.com/your-username/docker-security-vm.git
cd docker-security-vm
```

### **2. Build and Run**

Simply run:

```bash
docker compose up --build
```

This will:

* Build the Debian-based virtual machine
* Create the custom bridge network
* Launch Nginx, SSH, and Bun

---

## 🔍 Testing the Environment

### **1. Access Web Interface**

Visit:

```
http://172.18.0.100
```

### **2. SSH into the Container**

```bash
ssh me@172.18.0.100
# password: secret
```

### **3. Scan the VM with Nmap**

From your host:

```bash
nmap 172.18.0.100
```

You should see open ports for **22 (SSH)**, **80 (HTTP)**, and **3000 (Bun)**.

### **4. Analyze Traffic with Wireshark**

* Start Wireshark on your host machine.
* Select the Docker bridge interface (`br-...`).
* Filter by IP or protocol:

  ```
  ip.addr == 172.18.0.100
  ```

---

## 🧠 Example Use Cases

* Simulate **network penetration testing** on a controlled local environment.
* Study **port scanning behavior** and packet signatures using Wireshark.
* Test custom security scripts or web scanners safely.
* Practice **incident response and packet analysis** workflows.

---

## ⚠️ Security Notice

> This setup is intended for **educational and research purposes only**.
> Do **not** expose this container to the public internet or run it on production servers.

---

## 🧾 License

This project is open source under the **MIT License**.
Feel free to fork, modify, and experiment for your own security research.

---

## 👨‍💻 Author

**Abel Gebremichael**
*"Built this Docker VM as part of a computer security project"* 😄
