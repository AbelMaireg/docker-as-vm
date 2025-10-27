# Nmap analysis — demos & how to interpret results

This section shows four practical Nmap demos you can run from the **attacker** container (or any machine with network access to `web-net`). Each demo includes the exact command, what it does, sample (hypothetical) output, how to parse the results, and suggested next steps.

> Run these from the attacker container (it already has `nmap` installed):
>
> ```bash
> docker exec -it <attacker_container_name> sh
> # then run the nmap commands below
> ```

> Many Nmap scans (SYN `-sS`, `-O`) require root privileges. In the attacker container you can run them as root; on a host use `sudo`.

---

# 1) Host discovery (ping/ARP sweep)

```bash
nmap -sn 172.18.0.0/24 -oN scans/discovered_hosts.nmap
```

## What it does

* `-sn` — host discovery only (no port scan). Nmap pings/ARP/ICMP to find live hosts.
* `-oN discovered_hosts.nmap` — save output for easy parsing.

---

# 2) Full TCP port sweep + service/version detection

```bash
nmap -p- -sS -sV --version-all -T4 --reason -oX scans/all-net.xml 172.18.0.99 172.18.0.100 172.18.0.101
```

## What it does

* `-p-` — scan all 65,535 TCP ports.
* `-sS` — TCP SYN scan (fast; requires root).
* `-sV --version-all` — probe services to detect software and versions (more aggressive probes).
* `-T4` — faster timing (useful in lab; increase cautiously).
* `--reason` — show Nmap's reason behind port states.
* `-oA scans/full-172.18.0.100` — save output in three formats: `.nmap`, `.gnmap`, `.xml`.

---

# 3) OS detection (fingerprinting)

```bash
nmap -O --osscan-gues -v -oN scans/all-os-in-one.nmap 172.18.0.99 172.18.0.100 172.18.0.101
```

## What it does

* `-O` — enable OS detection (sends TCP/IP probes to fingerprint the stack).
* `--osscan-guess` — let Nmap make best-effort guesses when exact match is not found.
* `-v` — verbose (shows progress/details).
* `-oN` — normal output to a single file.

---

# 4) Nmap vulnerability script scan

```bash
nmap --script vuln -p- -sV -oN scans/all-vuln-in-one 172.18.0.99 172.18.0.100 172.18.0.101
```

## What it does

* `--script vuln` — run Nmap NSE scripts categorized as “vuln” (checks for well-known vulnerabilities).
* `-p-` — scan all TCP ports.
* `-sV` — service/version detection (needed by many vuln scripts).
* `-oN` — write normal output to file.

## How to interpret

* NSE scripts will print details and often include CVE IDs and references.
* Treat NSE results as *indicators* — verify manually before taking remediation actions.
* `No vulnerability` outputs mean the specific checked vector was not found, but there may be other issues.

## Post-scan action items

1. Export the results (XML is useful) and compile a prioritized list of findings.
2. For each CVE discovered:

   * Check CVE details and exploitability (NVD, vendor advisories).
   * Attempt safe reproduction in a controlled environment (snapshot/VM).
   * Apply patches, upgrade packages, or mitigate exposures (firewall, network segmentation).
3. Re-scan after fixes.

---

# Safety & operational notes

* **Only scan systems you own or are authorized to test.** These scans can be intrusive.
* In Docker, `-sS` and `-O` work best when the scanner has raw packet capabilities (root inside container). The `attacker` container already has `nmap` installed; running it as root inside the container is typically sufficient.
* NSE vulnerability scripts can generate false positives. Verify high-impact findings manually.
* Store scan outputs in `./scans` (the attacker container mounts `/home/me/scans` to the repo `scans/` directory) so results persist on the host.
