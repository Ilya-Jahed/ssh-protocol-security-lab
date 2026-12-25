# SSH Protocol Security Lab — presentation plan

**18 minutes, 12 slides, three presenters.** Each person has a six-minute block. Allocate 4 minutes 15 seconds of each block to terminal and Wireshark demos and 1 minute 45 seconds to diagrams. This gives approximately 71% demonstration and 29% explanation.

## 0:00–6:00 — Teammate 1, infrastructure and SSH handshake

| Slide | Time | Visual | Presenter action |
| --- | --- | --- | --- |
| 1. Architecture | 0:00–0:40 | Three-container diagram | Introduce the client, legitimate server, separate rogue host, and isolated bridge. |
| 2. SSH cryptographic chain | 0:40–1:45 | Four tools and six-step handshake diagram | Explain Curve25519, SHA-256, Ed25519, and authenticated encryption. |
| 3. Handshake on the wire | 1:45–4:00 | Live terminal + Wireshark | Run Part 1. Show versions, KEXINIT, ECDH Init/Reply, and the server host key. |
| 4. NEWKEYS and encrypted transport | 4:00–6:00 | Wireshark packet details | Show NEWKEYS, the first encrypted packet, and the visible TCP sequence field. Explain the implicit SSH counter and authentication tag. |

## 6:00–12:00 — Teammate 2, authentication and rogue host detection

| Slide | Time | Visual | Presenter action |
| --- | --- | --- | --- |
| 5. User authentication | 6:00–6:55 | Password vs public key diagram | Explain key possession, PK_OK, and the session identifier. |
| 6. Public-key authentication | 6:55–8:30 | Live terminal + Wireshark | Run Part 2 once. Show `PublicKey Auth Success`, packet type 60, and encrypted SSH transport. |
| 7. Host identity | 8:30–9:20 | Host key vs user key diagram | Explain TOFU and the trusted host-key record. |
| 8. Rogue host key rejected | 9:20–12:00 | Terminal warning + Wireshark | Use the warning log and second capture from the same run. Show the changed identity warning and restored legitimate mapping. |

## 12:00–18:00 — Teammate 3, tunneling and conclusion

| Slide | Time | Visual | Presenter action |
| --- | --- | --- | --- |
| 9. Channel multiplexing | 12:00–12:55 | Local-forwarding path diagram | Show how multiple logical channels use encrypted TCP 22, including the demo dashboard channel. |
| 10. Forwarding modes | 12:55–13:45 | Local, remote, dynamic comparison table | Explain where each listener runs and where the destination connection is made. |
| 11. Live local forwarding | 13:45–16:00 | Live terminal | Run Part 3, show the direct refusal and the fetched dashboard HTML. |
| 12. Traffic verification and recap | 16:00–18:00 | Wireshark + terminal counts | Show encrypted SSH, apply `tcp.port == 8888` and `http`, then show the zero displayed counts. Close by connecting host trust, authentication, and encryption. |

## Before the presentation

- [ ] Teammate 1 has the [Part 1 evidence](../part1_handshake/notes.md) and four screenshots ready.
- [ ] Teammate 2 has run the script and committed the [Part 2 evidence](../part2_auth_mitm/notes.md), including two captures, two logs, and four screenshots.
- [ ] Teammate 3 has run the script and committed the [Part 3 evidence](../part3_tunneling/notes.md), including the capture, HTML response, and five screenshots.
- [ ] After the teammate branches are available, assemble the deck as `presentation/ssh_lab_presentation.pptx`. Use the 12-slide order above and each teammate's named screenshots. The final presenter can keep a local copy of all three parts.
- [ ] Build and start the presentation lab ahead of time. Keep Wireshark and a terminal open and check all three containers are running.

Teammate 3 can retrieve Part 1 evidence from `main` and the Part 2 files from `part2-auth-mitm` on the team remote, using the paths in the checklist. If Part 2 has already been merged, the files are available on `main`. Import the screenshots into the deck and keep local copies of the captures and logs for fallback.

From the repository root, use the appropriate command for each live demo.

```bash
docker exec ssh-client /scripts/capture_part1_handshake.sh
docker exec ssh-client /scripts/capture_part2_auth_mitm.sh
docker exec ssh-client /scripts/capture_part3_tunneling.sh
```

## Offline fallback (capture files and recorded evidence)

Save a copy of the final teammate captures and logs locally before the presentation. If a live run fails or takes too long, switch immediately to the matching evidence below in Wireshark and the saved log or screenshot. Preserve the planned time block.

| Slide | Fallback file | What to display |
| --- | --- | --- |
| 3–4 | `part1_handshake/captures/01_normal_handshake.pcapng` | `ssh`, then version/KEX/ECDH/NEWKEYS filters from the Part 1 notes |
| 6 | `part2_auth_mitm/captures/02_auth_pubkey.pcapng` and `02_auth_pubkey_verbose.log` | `tcp.port == 22` and the saved type 60 and public-key authentication log lines |
| 8 | `part2_auth_mitm/captures/03_mitm_attack.pcapng` and `03_mitm_warning.log` | `ip.addr == 172.28.0.30 && ssh` and the host-key rejection warning |
| 11–12 | `part3_tunneling/captures/04_port_forwarding.pcapng` and `04_tunnel_http_response.html` | Saved HTML and direct-refusal screenshot, then `tcp.port == 22 && ssh`, `tcp.port == 8888`, and `http` |

Use Wireshark **File → Open** for the PCAPNG files and open the text logs or HTML from the host filesystem. If Wireshark is unavailable, use each part's screenshot checklist as the visual fallback. The Part 2 and Part 3 files are produced by the teammates' final runs, so collect them before the rehearsal.
