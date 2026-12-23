# Part 1 — SSH transport and handshake

## Four cryptographic tools in the chain

| Tool | Lab algorithm | Role |
| --- | --- | --- |
| 1. Key agreement | `curve25519-sha256` | Ephemeral Curve25519 public values let both peers compute a shared secret `K`. The secret remains local. |
| 2. Hash and key derivation | SHA-256 | Builds exchange hash `H` from the handshake transcript and derives directional session keys from `K`, `H`, and the session identifier. |
| 3. Digital signature | `ssh-ed25519` | The server signs `H` with its host private key. The client verifies the signature and checks the public host key against its trust record. |
| 4. Symmetric authenticated encryption | `chacha20-poly1305@openssh.com` (observed), or `aes256-gcm@openssh.com` | Encrypts session data and produces an authentication tag to detect tampering. |

The server configuration restricts negotiation to Curve25519, Ed25519, and the two authenticated ciphers. The supplied capture negotiated ChaCha20-Poly1305. [RFC 8731 — Curve25519 key exchange](https://www.rfc-editor.org/rfc/rfc8731.html), [RFC 4253 — transport](https://www.rfc-editor.org/rfc/rfc4253.html#section-7.2), [RFC 8709 — Ed25519](https://www.rfc-editor.org/rfc/rfc8709.html).

## Six steps of the SSH handshake

| Step | What happens | Capture evidence |
| --- | --- | --- |
| 1. TCP connect | Client opens a TCP connection to server port 22. | SYN, SYN/ACK, ACK (frames 1–3) |
| 2. Version exchange | Both endpoints identify their SSH version and implementation in readable text. | Frames 4 and 6, `SSH-2.0-OpenSSH_9.2p1` |
| 3. Algorithm negotiation | Each endpoint sends `SSH_MSG_KEXINIT`. The algorithms are chosen from the mutual lists using client preference. | Frames 8 and 10 (message 20) |
| 4. ECDH key exchange | The client sends its ephemeral public value. The server replies with its ephemeral public value, host key, and signature. Both calculate `K` and `H`. | Frames 11 and 12 (messages 30 and 31) |
| 5. Host verification and key derivation | Client verifies the server signature and trusted host identity. Directional encryption and integrity material is derived locally. | Server ECDH reply contains the host key and signature. Key derivation happens locally. |
| 6. NEWKEYS | Each peer activates the agreed keys for subsequent traffic after sending NEWKEYS. User authentication and session requests follow inside the encrypted transport. | Frames 12 and 13 (message 21), encrypted SSH from frame 15 |

The first exchange hash `H` becomes the session identifier (`Session_ID`), which binds later user authentication to this connection. [RFC 4253, sections 7–8](https://www.rfc-editor.org/rfc/rfc4253.html#section-7).

## Session packet structure

For ChaCha20-Poly1305, the observed cipher, the SSH transport packet can be drawn as follows.

```text
  implicit SSH seq_num (local packet counter, used to derive nonce)
                  |
                  v
  +--------------------------------------+------------------+
  | Encrypted Content                    | MAC / AEAD tag   |
  | length + padding length + payload    | Poly1305, 16 B   |
  | + padding                            |                  |
  +--------------------------------------+------------------+
```

- The encrypted payload includes SSH message codes, user authentication messages, channel data, and padding.
- The Poly1305 MAC authenticates the ciphertext. AES-GCM also combines encryption and integrity with an authentication tag.
- SSH `seq_num` is maintained independently in each direction and is implicit in this data flow. [OpenSSH ChaCha20-Poly1305 protocol](https://sources.debian.org/src/openssh/1%3A9.2p1-2%2Bdeb12u7/PROTOCOL.chacha20poly1305).
- TCP `Seq` and `Ack` remain visible in Wireshark and track TCP byte positions. The SSH packet counter serves the SSH cryptographic layer. SSH packets can span TCP segments.

The traditional SSH packet format also has a separately negotiated MAC where appropriate. This lab uses authenticated encryption, so the integrity field is an AEAD tag. [RFC 4253, section 6](https://www.rfc-editor.org/rfc/rfc4253.html#section-6), [RFC 5647 — SSH AES-GCM](https://www.rfc-editor.org/rfc/rfc5647.html).

## Wireshark screenshot checklist

Open [`01_normal_handshake.pcapng`](captures/01_normal_handshake.pcapng) in Wireshark. The supplied capture has 43 frames and was generated between `172.28.0.20` and `172.28.0.10`. Regenerated captures may use different frame numbers.

Save exactly these four screenshots in `screenshots/`, keeping the display filter visible in each image.

- [ ] `01_version_exchange.png` — apply `ssh.protocol`. Show frames 4 and 6 and expand one version string.
- [ ] `02_kexinit.png` — apply `ssh.message_code == 20`. Select frame 8 or 10 and expand KEX, host-key, encryption, and integrity algorithm lists.
- [ ] `03_ecdh.png` — apply `ssh.message_code == 30 || ssh.message_code == 31`. Show both the ECDH Init and Reply. Select the reply and expand the host key and signature fields.
- [ ] `04_newkeys_encrypted.png` — apply `ssh.message_code == 21 || (ssh && !ssh.protocol && !ssh.message_code)`. Show both NEWKEYS messages, select frame 15, and expand SSH protocol details to show `encryption:chacha20-poly1305@openssh.com`. The Info column may be blank on Wireshark 4.0.

## Terminal demonstration

From the repository root, regenerate the capture if needed and print the TShark summary.

```bash
docker exec ssh-client /scripts/capture_part1_handshake.sh
docker exec ssh-client tshark -r /captures/part1/01_normal_handshake.pcapng -Y ssh
```

The SSH command prints `labuser`, the server hostname, and its Linux version. Relate the readable initial negotiation to the encrypted packets that follow.
