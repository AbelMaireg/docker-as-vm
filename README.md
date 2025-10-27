## 🧠 Docker Virtual Network Lab — Client–Server–Router–Attacker Setup

This repository defines a **virtualized network environment** for computer security and networking experiments.
It simulates a small-scale network with isolated containers acting as a **client**, **server**, **router**, and **attacker** — all connected through a custom Docker bridge network.

The setup is ideal for testing:

* Network routing and HTTP proxying (via Nginx)
* Web service communication (via Bun)
* Service discovery, OS fingerprinting, and vulnerability scanning using Nmap
* Simulated penetration testing in a controlled environment

---

### 📂 Project Structure

```
.
├── compose.yml
├── nginx.conf
├── server.Dockerfile
├── client.Dockerfile
├── attacker.Dockerfile
├── index.ts
└── scans/                # Directory where attacker stores scan results
```

---

### 🕸️ Network Topology

All containers are connected through the **`web-net`** custom bridge network.

| Container    | Role                                       | IP Address     | Description                                     |
| ------------ | ------------------------------------------ | -------------- | ----------------------------------------------- |
| **router**   | NGINX reverse proxy                        | `172.18.0.99`  | Routes client requests to the server            |
| **server**   | Web application server (Bun + Nginx + SSH) | `172.18.0.100` | Hosts an HTTP API and serves web content        |
| **client**   | Simulated user machine                     | `172.18.0.101` | Sends HTTP requests to router/server            |
| **attacker** | Security testing node                      | `172.18.0.102` | Performs reconnaissance and vulnerability scans |

**Network definition (compose.yml):**

```yaml
networks:
  web-net:
    driver: bridge
    ipam:
      config:
        - subnet: 172.18.0.0/16
          gateway: 172.18.0.1
```

---

### ⚙️ Services Overview

#### 🧩 Router — `nginx:1.29`

* Acts as a **reverse proxy** between the client and server.
* Defined in [`nginx.conf`](./nginx.conf).
* Forwards:

  * `/` → `http://172.18.0.100`
  * `/bun/*` → `http://172.18.0.100:3000` (Bun app)

Example:

```bash
curl http://172.18.0.99/bun/api/status
# → routed internally to http://172.18.0.100:3000/api/status
```

---

#### 💻 Server — `server.Dockerfile`

* Debian-based image running:

  * **Nginx**
  * **OpenSSH Server**
  * **Bun Runtime** (for backend API)
* Exposes ports **80**, **22**, and **3000**
* Hosts a Bun app (`index.ts`) providing REST-style routes:

```ts
"/api/status" → "OK"
"/users/:id" → dynamic user response
"/api/posts" → accepts POST JSON
```

To test from client or host:

```bash
curl http://172.18.0.100/api/status
# OR through router
curl http://172.18.0.99/bun/api/status
```

---

#### 🧠 Client — `client.Dockerfile`

* Lightweight Debian container with **curl** installed.
* Used for making test requests and observing routing behavior.
* Example:

  ```bash
  curl http://172.18.0.99
  curl http://172.18.0.99/bun/api/status
  ```

---

#### 🧨 Attacker — `attacker.Dockerfile`

* Debian-based security node for **network reconnaissance**.
* Tools preinstalled:

  * `nmap` – network and service scanning
  * `iproute2`, `tcpdump`, `curl` – utilities for packet inspection and testing
* Mounts `./scans` for saving results.

---

### 🧰 Setup & Run

1. **Build and start the lab**

   ```bash
   docker compose up --build
   ```

2. **Access any container interactively**

   ```bash
   docker exec -it css-project-client bash
   docker exec -it css-project-server bash
   docker exec -it css-project-attacker bash
   ```

3. **Stop the lab**

   ```bash
   docker compose down
   ```

---

### 🔍 Network Scanning & Analysis (from Attacker)

The **attacker** container can be used to perform comprehensive scans against the internal network.

#### 1. Discover live hosts

```bash
nmap -sn 172.18.0.0/24 -oG /home/me/scans/discovered.gnmap
grep Up /home/me/scans/discovered.gnmap
```

#### 2. Full service + OS + vulnerability scan

```bash
nmap -p- -sS -sV -O --osscan-guess --script "default,vuln,vulners" \
  -oA /home/me/scans/full-172.18.0.100 172.18.0.100
```

#### 3. Analyze results

* `-sV` → service and version detection
* `-O` → OS fingerprinting
* `--script vuln,vulners` → detect known vulnerabilities (CVE-based)
* Outputs are stored in `/home/me/scans/` (mounted to `./scans/` on the host)

---

### 🧩 Example: Simulated Test Flow

1. Client sends request → `curl http://172.18.0.99/bun/api/status`
2. Router proxies it to → `172.18.0.100:3000/api/status`
3. Server (Bun) responds with `"OK"`
4. Attacker scans → discovers open ports and detects OS

---

### ⚠️ Ethical Use Notice

> This environment is **for educational and research purposes only**.
> Do not use these tools or configurations to scan or attack networks you do not own or control.
> The included Nmap vulnerability scripts are designed for **authorized penetration testing** in a sandboxed environment.

---

### 🧾 Summary

| Component    | Purpose                    | Key Tools                 |
| ------------ | -------------------------- | ------------------------- |
| **Router**   | Routes and proxies traffic | Nginx                     |
| **Server**   | Hosts Bun web app & SSH    | Nginx, Bun, OpenSSH       |
| **Client**   | Simulated user requests    | curl                      |
| **Attacker** | Network reconnaissance     | Nmap, tcpdump             |
| **Network**  | Shared Docker bridge       | Custom IPAM 172.18.0.0/16 |

---

### ✅ Example Output (Expected)

```bash
➜ docker exec -it css-project-client curl http://172.18.0.99/bun/api/status
OK

➜ docker exec -it css-project-attacker nmap -sV 172.18.0.100
PORT     STATE SERVICE VERSION
22/tcp   open  ssh     OpenSSH 8.9p1 Ubuntu
80/tcp   open  http    nginx 1.29.0
3000/tcp open  http    Bun server
```

---

### 🧱 Author’s Note

This setup provides a controlled, reproducible environment for exploring:

* Docker networking and IP-based routing
* HTTP proxying and reverse proxy configuration
* Vulnerability scanning techniques
* Secure coding and service hardening practices

It serves as a great **hands-on lab for Computer Security and Networking courses**.
