# Part 2 — Public-key authentication and host-key verification

## Run and collect evidence

From the repository root after starting the lab, run the following commands.

```bash
docker exec ssh-client /scripts/capture_part2_auth_mitm.sh
docker exec ssh-client grep -E 'Offering public key:|receive packet: type 60|Server accepts key:|Authenticated to .*publickey' /captures/part2/02_auth_pubkey_verbose.log
docker exec ssh-client cat /captures/part2/03_mitm_warning.log
docker exec ssh-client getent hosts gpu-server
```

The script runs both phases and overwrites the two captures and two logs in `part2_auth_mitm/captures/`. The frame numbers below refer to the committed captures.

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
4. The server returns `SSH_MSG_USERAUTH_SUCCESS` when authentication is complete.

The `Session_ID` is the exchange hash from the first key exchange and stays fixed across rekeys within that SSH connection. A new connection has a new exchange hash, so replaying a captured user-authentication signature in that connection fails verification. The verbose log identifies the authentication messages. Wireshark shows encrypted SSH payloads after `NEWKEYS`. [RFC 4252, section 7](https://www.rfc-editor.org/rfc/rfc4252.html#section-7) and [RFC 4253, section 7.2](https://www.rfc-editor.org/rfc/rfc4253.html#section-7.2).

This run used OpenSSH's `publickey-hostbound-v00@openssh.com` variant, which also includes the server's host key in the signed request. The log records Ed25519 signing followed by `SSH_MSG_USERAUTH_SUCCESS` (type 52). [OpenSSH host-bound authentication](https://www.openssh.org/agent-restrict.html).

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

The server signs the key-exchange hash with its host private key. That hash covers both sides' key-exchange messages, so a modification to the exchanged values invalidates the signature for that transcript. The client also checks that the offered host key matches `known_hosts`. A signature made with the alternate container's own key can verify under that key, but the trust check for `gpu-server` rejects it. The script restores `gpu-server` to `172.28.0.10` after the capture. [RFC 4253, section 8](https://www.rfc-editor.org/rfc/rfc4253.html#section-8).

## Final-run evidence

The Part 2 script completed both phases. `tcpdump` reported zero dropped packets for both captures.

| Artifact | Observed result | Image |
| --- | --- | --- |
| [`02_auth_pubkey_verbose.log`](captures/02_auth_pubkey_verbose.log) | `Offering public key`, `receive packet: type 60`, `Server accepts key`, and login using `publickey`. | [Rendered log excerpt](screenshots/01_pubkey_pk_ok.png) |
| [`02_auth_pubkey.pcapng`](captures/02_auth_pubkey.pcapng) | 40 frames. `NEWKEYS` in frames 12 and 13. Frame 20 shows an encrypted client payload with `tcp.port == 22`. | [Wireshark screenshot](screenshots/02_pubkey_encrypted.png) |
| [`03_mitm_warning.log`](captures/03_mitm_warning.log) | `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!` and `Host key verification failed.` | [Rendered log excerpt](screenshots/03_rogue_host_warning.png) |
| [`03_mitm_attack.pcapng`](captures/03_mitm_attack.pcapng) | 16 frames. Frame 12 shows the Ed25519 host key offered by `172.28.0.30`. | [Wireshark screenshot](screenshots/04_rogue_handshake.png) |

Phase B returned SSH exit `255`. After the script, `getent hosts gpu-server` returned `172.28.0.10 gpu-server`.

## متن دموی زندهٔ شش‌دقیقه‌ای

**۶:۰۰ تا ۸:۳۰ — احراز هویت با کلید عمومی.** اسکریپت را از ترمینال اجرا کن. در خروجی `ssh -vvv` ابتدا `Offering public key` و بعد نوع بستهٔ ۶۰ (`PK_OK`) را نشان بده. بگو سرور در این مرحله اعلام می‌کند که کلید عمومی برای این حساب پذیرفتنی است. سپس `Authenticated … using "publickey"` را نشان بده و توضیح بده که کلاینت درخواست حاوی شناسهٔ نشست را با کلید خصوصی خودش امضا می‌کند. اگر همان امضا را در اتصال جدید بازپخش کنیم، با شناسهٔ نشست جدید اعتبارسنجی نمی‌شود. در Wireshark فیلتر `tcp.port == 22` را بزن، `NEWKEYS` و بستهٔ رمز‌شدهٔ بعدی را نشان بده و بگو که ترتیب پیام‌های احراز هویت را از لاگ کلاینت می‌خوانیم. کلید خصوصی روی کلاینت می‌ماند.

**۸:۳۰ تا ۱۲:۰۰ — رد کلید میزبان متفاوت.** لاگ فاز دوم همان اجرا را باز کن و `REMOTE HOST IDENTIFICATION HAS CHANGED!` و `Host key verification failed.` را نشان بده. در کپچر دوم به پاسخ تبادل کلید از `172.28.0.30` اشاره کن. کلید کاربر هویت حساب را برای سرور اثبات می‌کند و کلید میزبان هویت سرور را برای کلاینت. امضای میزبان به محتوای تبادل کلید وابسته است و `known_hosts` کلید مورد اعتماد برای نام `gpu-server` را مشخص می‌کند. کلاینت با دیدن کلید متفاوت پیش از احراز هویت کاربر اتصال را رد می‌کند. آخر دمو با `docker exec ssh-client getent hosts gpu-server` برگشت نام میزبان به `172.28.0.10` را نشان بده.
