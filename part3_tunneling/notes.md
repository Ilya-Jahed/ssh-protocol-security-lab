# Part 3 — SSH channel multiplexing and port forwarding

## Run and collect evidence

From the repository root after starting the lab, run the following commands.

```bash
docker exec ssh-client /scripts/capture_part3_tunneling.sh
docker exec ssh-client cat /captures/part3/04_tunnel_http_response.html
```

The script resets the lab, establishes the legitimate host key, checks direct access, opens the tunnel, fetches the dashboard, closes the tunnel, and verifies the Ethernet capture. Keep `04_port_forwarding.pcapng` and `04_tunnel_http_response.html` in `captures/` for the final presentation.

## Channel multiplexing over TCP 22

A single SSH transport connection can carry several logical channels, such as a remote shell, command output, and forwarded TCP connections. Each channel has an identifier and flow-control window. SSH carries the channel messages inside its encrypted transport, allowing application traffic to share one TCP connection. [RFC 4254, section 5](https://www.rfc-editor.org/rfc/rfc4254.html#section-5).

The local-forwarding demonstration uses a `direct-tcpip` channel and this path.

```text
ssh-client                                  ssh-server
curl 127.0.0.1:8888                         HTTP 127.0.0.1:8888
         |                                          ^
         v                                          |
    SSH local listener ===== encrypted TCP 22 ===== sshd
           (lo)                    eth0               (lo)
```

The dashboard's HTTP listener is bound to the server's loopback interface. Direct access to `gpu-server:8888` therefore fails. The SSH server opens the connection to its own loopback dashboard on behalf of the local-forwarding channel.

## Local, remote, and dynamic forwarding

| Mode | Listener | Where the destination connection is made | Typical lab use |
| --- | --- | --- | --- |
| Local (`-L`) | SSH client | SSH server side | Reach the server's loopback dashboard from client port 8888 |
| Remote (`-R`) | SSH server | SSH client side | Make a client-side lab service accessible from the server side |
| Dynamic (`-D`) | SOCKS listener on the SSH client | SSH server side, destination selected for each SOCKS request | Forward traffic from an authorized SOCKS-capable lab application |

The implemented demonstration is local forwarding. Its forwarding argument is `-L 8888:127.0.0.1:8888`. [OpenSSH ssh(1), forwarding options](https://man.openbsd.org/ssh.1).

## Wireshark verification and record

The direct access test runs before capture begins. The script captures `tcp port 22 or tcp port 8888` on the client's `eth0` interface while the SSH tunnel is open. The capture therefore includes the SSH packets crossing the bridge during forwarding.

The dry run obtained the expected dashboard and reported 17 encrypted SSH packets on TCP 22, zero TCP 8888 packets, and zero plaintext HTTP packets on `eth0`. Frame counts can vary on a new run. These checks cover the captured interface, traffic filter, and forwarding interval.

Record your own final-run results here.

| Test | Expected | Your result |
| --- | --- | --- |
| Direct `http://gpu-server:8888` | Connection refused, curl exit 7 | ____ |
| Tunneled `http://127.0.0.1:8888` | Internal Lab Dashboard HTML | ____ |
| Encrypted SSH packets on port 22 | Greater than 0 | ____ |
| TCP packets on port 8888 on `eth0` | 0 | ____ |
| Plaintext HTTP packets on `eth0` | 0 | ____ |

Open `captures/04_port_forwarding.pcapng` in Wireshark and save these screenshots inside `screenshots/`.

- [ ] `01_direct_refused.png` — terminal output showing `Connection refused` and curl exit 7 from Test 1.
- [ ] `02_tunneled_dashboard.png` — terminal showing the saved HTML heading `Internal Lab Dashboard (127.0.0.1:8888)` and successful tunnel fetch.
- [ ] `03_encrypted_ssh.png` — display filter `tcp.port == 22 && ssh`. Select a post-NEWKEYS frame and expand SSH protocol details to show the negotiated encryption. The optional filter `ssh && !ssh.protocol && !ssh.message_code` selects the encrypted ChaCha20 frames in the supplied TShark version.
- [ ] `04_no_port_8888.png` — display filter `tcp.port == 8888`, with the status bar showing zero displayed packets.
- [ ] `05_no_plaintext_http.png` — display filter `http`, with the status bar showing zero displayed packets. The saved HTML response separately shows that the application request succeeded.

## Ready-to-submit checklist

- [ ] Final capture and HTML response saved in `captures/`.
- [ ] All five screenshots and the result table are complete.
- [ ] The tunnel script completed with exit code 0 and closed its tunnel.
- [ ] The final slides follow the [18-minute presentation plan](../presentation/README.md).
- [ ] The Part 3 evidence and assembled deck are committed on `part3-tunneling`.

Use the [branch workflow in the main README](../README.md#part-3--teammate-3-hand-off) to submit the part.
