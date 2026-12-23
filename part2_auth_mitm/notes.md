# Part 2 — Public-key authentication and host-key verification

## Run and collect evidence

From the repository root after starting the lab, run the following commands.

```bash
docker exec ssh-client /scripts/capture_part2_auth_mitm.sh
docker exec ssh-client grep -E 'receive packet: type 60|Server accepts key:|using "publickey"' /captures/part2/02_auth_pubkey_verbose.log
docker exec ssh-client cat /captures/part2/03_mitm_warning.log
```

The script creates two captures and two logs in `part2_auth_mitm/captures/`. Keep these final-run artifacts for the presentation.

## Password vs public-key authentication

| Property | Password | Public key (Ed25519 in this lab) |
| --- | --- | --- |
| Credential | User knows a shared password | User possesses a private signing key |
| Server validation | Checks the supplied password against its account configuration | Checks the authorized public key and validates a signature |
| Data carried inside SSH | Password authentication request, already under transport encryption | Public-key information and a signature bound to the session |
| Lab evidence | The original Part 1 run used the lab password before the user key was installed | Phase A prints `PublicKey Auth Success` and logs `using "publickey"` |

The private user key stays in the client container. The server's `~/.ssh/authorized_keys` contains the corresponding public key. [RFC 4252, sections 7–8](https://www.rfc-editor.org/rfc/rfc4252.html#section-7).

### PK_OK and Session_ID

1. In the captured authentication flow, the client offers its public key in an unsigned user-authentication request (an optional probe in the protocol).
2. `SSH_MSG_USERAUTH_PK_OK` (type 60) indicates the offered key is acceptable for that account.
3. The client signs a request containing `Session_ID`, the account name, service name, and public-key details. The server verifies the signature.
4. The server returns success when authentication is complete. A signature from a different SSH session fails verification because its identifier differs.

The `Session_ID` is the hash from the first key exchange. The `PK_OK` message precedes proof of private-key possession. The messages run inside the encrypted transport and the verbose client log supplies evidence of their contents. [RFC 4252, section 7](https://www.rfc-editor.org/rfc/rfc4252.html#section-7).

## Host key vs user key

| Property | Host key | User key |
| --- | --- | --- |
| Identity | Server machine | Login user |
| Private-key location | Server `/etc/ssh/ssh_host_ed25519_key` | Client `/root/.ssh/id_ed25519` |
| Trusted public-key location | Client `/root/.ssh/known_hosts` | Server `/home/labuser/.ssh/authorized_keys` |
| Used during | Transport key exchange | User authentication after NEWKEYS |
| Purpose | Authenticate the server against the remembered identity | Prove access to the authorized user key |

### MITM detection in this isolated lab

On the initial connection, `StrictHostKeyChecking=accept-new` records the legitimate server's host key. This behavior is trust on first use (TOFU). If the hostname is redirected to another machine with a different host key, the recorded key and offered key differ. The client uses strict host-key checking in Phase B and rejects the connection before user authentication. A new hostname should be trusted only after its identity is verified through a trusted channel. [OpenSSH ssh_config(5), StrictHostKeyChecking](https://man.openbsd.org/ssh_config.5#StrictHostKeyChecking).

The local demonstration redirects only the lab hostname to the separate `mitm-attacker` container. It illustrates the host-key defense by observing the rejected handshake. The script immediately restores `gpu-server` to `172.28.0.10` after the capture.

## Final-run record and screenshot checklist

Fill in the results from your own run. The verified dry run produced `PublicKey Auth Success`, received type 60, authenticated using `publickey`, and rejected the rogue host with exit code 255.

| Evidence to record | Your result |
| --- | --- |
| PK_OK, type 60 log line | ____ |
| Public-key authentication success | ____ |
| Host key verification warning and SSH exit code | ____ |
| Restored `gpu-server` address (`172.28.0.10`) | ____ |

Save these files inside `screenshots/`.

- [ ] `01_pubkey_pk_ok.png` — show packet type 60, `Server accepts key`, and `Authenticated ... using "publickey"` in the verbose terminal log.
- [ ] `02_pubkey_encrypted.png` — open `captures/02_auth_pubkey.pcapng`, apply `ssh`, then use `ssh && !ssh.protocol && !ssh.message_code` to inspect post-NEWKEYS traffic. Expand the SSH encryption details.
- [ ] `03_rogue_host_warning.png` — show `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!` and `Host key verification failed.` from the saved warning log.
- [ ] `04_rogue_handshake.png` — open `captures/03_mitm_attack.pcapng`, apply `ip.addr == 172.28.0.30 && ssh`, and select the server's key-exchange reply. Show the rogue IP and host key in the packet details.

## Ready-to-submit checklist

- [ ] Both real PCAPNG files (`02_auth_pubkey.pcapng`, `03_mitm_attack.pcapng`) are saved.
- [ ] Both logs (`02_auth_pubkey_verbose.log`, `03_mitm_warning.log`) are saved.
- [ ] The four screenshots and completed result table are committed on `part2-auth-mitm`.
- [ ] The lab hostname is restored. Check with `docker exec ssh-client getent hosts gpu-server`.

Use the [branch workflow in the main README](../README.md#part-2--teammate-2-hand-off) to submit the part.
