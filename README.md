# SSH Protocol Security Lab

A three-person practical study of SSH transport security, public-key authentication, host identity verification, and local port forwarding. Each part uses a separate capture from the same isolated Docker lab, so the demonstrations can be reproduced independently.

## Lab architecture

```text
             ssh_lab_net (isolated bridge, 172.28.0.0/24)

        +---------------------+      SSH TCP 22      +----------------------+
        | ssh-client          | <------------------> | ssh-server           |
        | 172.28.0.20         |                      | 172.28.0.10          |
        | tcpdump / TShark    |                      | Ed25519 host key     |
        | local tunnel :8888  |                      | HTTP 127.0.0.1:8888  |
        +----------+----------+                      +----------------------+
                   |
                   | TCP 22 (Part 2 host-key mismatch test)
                   v
        +---------------------+
        | mitm-attacker       |
        | 172.28.0.30         |
        | separate host key   |
        +---------------------+
```

The client resolves `gpu-server` through `/etc/hosts`. It normally points to `172.28.0.10`. The Part 2 script temporarily points it to the rogue lab server, demonstrates host-key rejection, and restores the legitimate address. Captures are saved directly to the host repository through Docker bind mounts.

The network is internal and has no published host ports. The dashboard listens on the SSH server's loopback interface. The supplied credentials are disposable lab credentials for this isolated environment.

## Quickstart

Install Docker with Compose v2, Git, and Wireshark on the host. Work from your own local checkout of the team repository and start Docker Desktop or the Docker Engine.

```bash
cd lab && docker compose up -d --build
docker compose ps
cd ..
```

In Windows PowerShell 5.1, run `cd lab` and `docker compose up -d --build` as separate commands. The first build downloads Debian packages. All three containers should report `Up`.

From the repository root, confirm connectivity and reset the lab before demonstrations.

```bash
docker exec ssh-client ping -c 3 gpu-server
docker exec ssh-client ping -c 3 172.28.0.30
docker exec ssh-client /scripts/reset_lab.sh
```

Run one capture script at a time in each local lab. The scripts use the shared client, so independent teammate checkouts on separate machines avoid interference. Files in each `captures/` directory are overwritten when that part is rerun.

## Division of labor

| Person | Part | Responsibilities | Deliverables |
| --- | --- | --- | --- |
| Teammate 1 | Part 1 — Infrastructure + handshake | Maintain Docker lab and explain SSH algorithm negotiation, key exchange, and encrypted transport | Part 1 capture, notes, four screenshots, slides 1–4 |
| Teammate 2 | Part 2 — Public-key auth + MITM | Demonstrate public-key authentication and rejection of the rogue host key | Two captures, two logs, completed notes, four screenshots, slides 5–8 |
| Teammate 3 | Part 3 — Port forwarding + final slides | Demonstrate local forwarding, verify encrypted traffic, and assemble the final deck | Capture, HTML response, completed notes, five screenshots, slides 9–12 and final deck |

## Part 1 — Infrastructure and handshake

The verified capture is already in [`part1_handshake/captures/01_normal_handshake.pcapng`](part1_handshake/captures/01_normal_handshake.pcapng). To regenerate it, run the following command.

```bash
docker exec ssh-client /scripts/capture_part1_handshake.sh
```

Open the capture in Wireshark and save these screenshots under `part1_handshake/screenshots/`.

| Screenshot | Display filter |
| --- | --- |
| `01_version_exchange.png` | `ssh.protocol` |
| `02_kexinit.png` | `ssh.message_code == 20` |
| `03_ecdh.png` | `ssh.message_code == 30 \|\| ssh.message_code == 31` |
| `04_newkeys_encrypted.png` | `ssh.message_code == 21 \|\| (ssh && !ssh.protocol && !ssh.message_code)` |

Expand the SSH protocol details for the relevant frame. Wireshark/TShark 4.0 may leave the Info column blank for ChaCha20-encrypted packets, so show the encryption field in the protocol tree after NEWKEYS.

Follow the presentation and screenshot guidance in [Part 1 notes](part1_handshake/notes.md). Teammate 1 prepares the Part 1 evidence on `main` for review.

## Part 2 — Teammate 2 hand-off

Once the reviewed `main` branch is available on the team remote, create your feature branch from it.

```bash
git switch main
git pull --ff-only origin main
git switch -c part2-auth-mitm
```

If the branch already exists locally, use `git switch part2-auth-mitm`.

Run the complete capture and display the authentication and warning evidence.

```bash
docker exec ssh-client /scripts/capture_part2_auth_mitm.sh
docker exec ssh-client grep -E 'receive packet: type 60|Server accepts key:|using "publickey"' /captures/part2/02_auth_pubkey_verbose.log
docker exec ssh-client cat /captures/part2/03_mitm_warning.log
```

Expected results include `PublicKey Auth Success` and `REMOTE HOST IDENTIFICATION HAS CHANGED!`. The script handles the expected SSH failure in Phase B and exits successfully when both phases pass.

Open the captures in `part2_auth_mitm/captures/`. Save the following screenshots in `part2_auth_mitm/screenshots/`.

| Screenshot | Source or display filter |
| --- | --- |
| `01_pubkey_pk_ok.png` | Terminal, verbose log lines showing packet type 60, server accepts key, and public-key authentication |
| `02_pubkey_encrypted.png` | `02_auth_pubkey.pcapng` — `ssh` and post-NEWKEYS protocol details |
| `03_rogue_host_warning.png` | Terminal, warning log with changed host identification and verification failure |
| `04_rogue_handshake.png` | `03_mitm_attack.pcapng` — `ip.addr == 172.28.0.30 && ssh` |

Complete the [Part 2 notes](part2_auth_mitm/notes.md), retain both real captures and logs, and commit only your part's files.

```bash
git add part2_auth_mitm/
git status --short
git commit -m "Add Part 2 authentication and host-key verification evidence"
git push -u origin part2-auth-mitm
```

## Part 3 — Teammate 3 hand-off

Create your feature branch from the reviewed `main` branch.

```bash
git switch main
git pull --ff-only origin main
git switch -c part3-tunneling
```

If the branch already exists locally, use `git switch part3-tunneling`.

Run the complete forwarding demonstration and inspect the saved dashboard response.

```bash
docker exec ssh-client /scripts/capture_part3_tunneling.sh
docker exec ssh-client cat /captures/part3/04_tunnel_http_response.html
```

The expected script output shows direct connection refusal, the internal dashboard heading, a positive encrypted SSH packet count, and zero TCP port 8888 or plaintext HTTP packets on the captured Ethernet interface.

Open `part3_tunneling/captures/04_port_forwarding.pcapng` in Wireshark. Save the following screenshots in `part3_tunneling/screenshots/`.

| Screenshot | Source or display filter |
| --- | --- |
| `01_direct_refused.png` | Terminal, direct curl failure and connection refusal |
| `02_tunneled_dashboard.png` | Terminal, saved HTML with the internal dashboard heading |
| `03_encrypted_ssh.png` | `tcp.port == 22 && ssh` |
| `04_no_port_8888.png` | `tcp.port == 8888` (Displayed: 0) |
| `05_no_plaintext_http.png` | `http` (Displayed: 0) |

Complete the [Part 3 notes](part3_tunneling/notes.md). Keep your capture, HTML response, screenshots, and final slides. Use the [presentation plan](presentation/README.md) to assemble the deck.

```bash
git add part3_tunneling/ presentation/
git status --short
git commit -m "Add Part 3 tunnel evidence and presentation"
git push -u origin part3-tunneling
```

## Final hand-off

Before opening a pull request, confirm your expected files appear in `git status` and your screenshots show the display filter and relevant evidence. Keep private keys inside the lab containers. The two teammate branches can be reviewed and merged into `main` by the repository maintainer.

Reset the client after finishing your capture.

```bash
docker exec ssh-client /scripts/reset_lab.sh
```

To stop your local lab when finished, run `docker compose -f lab/docker-compose.yml stop` from the repository root.
