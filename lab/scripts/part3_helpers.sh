#!/bin/bash
# Helper functions for Part 3 (sourced by capture_part3_tunneling.sh).
# Keeps the main script focused on the core SSH tunneling & multiplexing flow.

section() {
    printf '\n============================================================\n'
    printf '  %s\n' "$1"
    printf '============================================================\n'
}

init_part3_env() {
    capture_file=/captures/part3/04_port_forwarding.pcapng
    response_file=/captures/part3/04_tunnel_http_response.html
    mux_log=/captures/part3/04_mux_verbose.log
    converted_file="${capture_file}.tmp"
    tcpdump_pid=
    tunnel_dir=$(mktemp -d /tmp/ssh-lab-tunnel.XXXXXX)
    control_socket="$tunnel_dir/control"

    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
}

cleanup() {
    if [[ -S "$control_socket" ]]; then
        ssh -S "$control_socket" -O exit labuser@gpu-server >/dev/null 2>&1 || true
    fi
    stop_tcpdump || true
    rm -f -- "$converted_file" "$control_socket"
    rmdir -- "$tunnel_dir"
}

stop_tcpdump() {
    if [[ -n "$tcpdump_pid" ]]; then
        kill -INT "$tcpdump_pid" 2>/dev/null || true
        wait "$tcpdump_pid" || true
        tcpdump_pid=
    fi
}

format_mux_log() {
    awk '
        !s1  && /^OpenSSH_/ { print "=== [1] SSH Client Init & TCP Connection ==="; s1=1 }
        !s2  && /^debug1: identity file / { print "\n=== [2] Checking Local Identity Files (Keys) ==="; s2=1 }
        !s3  && /^debug1: Local version string / { print "\n=== [3] Protocol Version Exchange & Compatibility ==="; s3=1 }
        !s4  && /^debug1: SSH2_MSG_KEXINIT sent/ { print "\n=== [4] Key Exchange (KEXINIT, Algorithm Negotiation & ECDH) ==="; s4=1 }
        !s5  && /^debug1: Server host key: / { print "\n=== [5] Server Host Key Verification (known_hosts) ==="; s5=1 }
        !s6  && /^debug1: ssh_packet_send2_wrapped: resetting send seqnr/ { print "\n=== [6] Switching to Encryption (NEWKEYS & EXT_INFO) ==="; s6=1 }
        !s7  && /^debug1: Authentications that can continue: / { print "\n=== [7] User Authentication (publickey -> keyboard-interactive -> password) ==="; s7=1 }
        !s8  && /^debug1: Local connections to LOCALHOST:8888/ { print "\n=== [8] Local Port Forwarding (-L 8888) & Control Socket Setup (-M -S) ==="; s8=1 }
        !s9  && /^debug1: Connection to port 8888 forwarding/ { print "\n=== [9] First Data Channel: direct-tcpip (curl -> 127.0.0.1:8888) ==="; s9=1 }
        /^=== \[11\] Second channel/ { in_s11=1 }
        in_s11 && /^debug1: multiplexing control connection/ {
            if (!s11_mux) {
                s11_mux=1
            } else if (!s12) {
                print "\n=== [12] Master Teardown (-O exit) & Final Stats ==="
                s12=1
            }
        }
        { print }
    ' "$mux_log" > "${mux_log}.tmp" && mv -f -- "${mux_log}.tmp" "$mux_log"
}

verify_capture() {
    editcap -F pcapng "$capture_file" "$converted_file"
    mv -f -- "$converted_file" "$capture_file"

    # TShark 4.0 may omit the Info label for encrypted ChaCha20 packets.
    encrypted_packets=$(tshark -r "$capture_file" -Y 'tcp.port == 22 && ssh && !ssh.protocol && !ssh.message_code' -V \
        | awk '/SSH Version 2 \(encryption:/ {count++} END {print count+0}')
    port_8888_packets=$(tshark -r "$capture_file" -Y 'tcp.port == 8888' -T fields -e frame.number | awk 'END {print NR+0}')
    http_packets=$(tshark -r "$capture_file" -Y http -T fields -e frame.number | awk 'END {print NR+0}')

    printf '  %-38s %d\n' "Encrypted SSH packets (TCP 22):" "$encrypted_packets"
    printf '  %-38s %d\n' "TCP port 8888 packets on eth0:" "$port_8888_packets"
    printf '  %-38s %d\n' "Plaintext HTTP packets on eth0:" "$http_packets"

    if (( encrypted_packets == 0 || port_8888_packets != 0 || http_packets != 0 )); then
        printf '\n[FAIL] The capture did not demonstrate the expected encrypted tunnel traffic.\n' >&2
        exit 1
    fi
    printf '\n[PASS] All Part 3 checks succeeded.\n'
}
