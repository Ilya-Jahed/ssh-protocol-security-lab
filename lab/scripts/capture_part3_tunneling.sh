#!/bin/bash
set -euo pipefail

capture_file=/captures/part3/04_port_forwarding.pcapng
response_file=/captures/part3/04_tunnel_http_response.html
mux_log=/captures/part3/04_mux_verbose.log
converted_file="${capture_file}.tmp"
tcpdump_pid=
tunnel_dir=$(mktemp -d /tmp/ssh-lab-tunnel.XXXXXX)
control_socket="$tunnel_dir/control"

cleanup() {
    if [[ -S "$control_socket" ]]; then
        ssh -S "$control_socket" -O exit labuser@gpu-server >/dev/null 2>&1 || true
    fi
    if [[ -n "$tcpdump_pid" ]]; then
        kill -INT "$tcpdump_pid" 2>/dev/null || true
        wait "$tcpdump_pid" || true
    fi
    rm -f -- "$converted_file" "$control_socket"
    rmdir -- "$tunnel_dir"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

/scripts/reset_lab.sh
sshpass -p labpass ssh -o StrictHostKeyChecking=accept-new labuser@gpu-server true

printf '\nTest 1 - Direct port 8888 access\n'
direct_status=0
direct_result=$(curl -sS --max-time 3 -v http://gpu-server:8888 2>&1) || direct_status=$?
printf '%s\n' "$direct_result"
if (( direct_status != 7 )) || [[ "$direct_result" != *'Connection refused'* ]]; then
    printf 'Expected a direct TCP connection refusal on port 8888.\n' >&2
    exit 1
fi
printf 'Direct access refused (curl exit %d).\n' "$direct_status"

printf '\nTest 2 - SSH local port forwarding\n'
tcpdump -i eth0 -U -w "$capture_file" 'tcp port 22 or tcp port 8888' &
tcpdump_pid=$!
sleep 1
kill -0 "$tcpdump_pid"

# A private control socket lets cleanup close this exact tunnel.
: > "$mux_log"
sshpass -p labpass ssh -f -N -L 8888:127.0.0.1:8888 -o StrictHostKeyChecking=accept-new \
    -o ExitOnForwardFailure=yes -M -S "$control_socket" -v -E "$mux_log" labuser@gpu-server
sleep 1
curl -sS --max-time 5 http://127.0.0.1:8888 -o "$response_file"
grep -F 'Internal Lab Dashboard (127.0.0.1:8888)' "$response_file"

printf '\nTest 3 - Channel multiplexing over one TCP 22 connection\n'
{
    printf '\n=== Control socket metadata ===\n'
    ls -la "$tunnel_dir"
    ssh -S "$control_socket" -O check labuser@gpu-server
    printf '\n=== Second channel (session) verbose log ===\n'
} >> "$mux_log" 2>&1
tcp22_conns_before=$(ss -Htn state established dst 172.28.0.10 dport = :22 | awk 'END {print NR+0}')
printf 'Active TCP 22 connections before second channel: %d\n' "$tcp22_conns_before"
mux_output=$(ssh -v -S "$control_socket" labuser@gpu-server 'whoami && hostname' 2>> "$mux_log")
printf 'Second channel (session) output:\n%s\n' "$mux_output"
tcp22_conns_after=$(ss -Htn state established dst 172.28.0.10 dport = :22 | awk 'END {print NR+0}')
printf 'Active TCP 22 connections during/after second channel: %d\n' "$tcp22_conns_after"
printf 'Verbose multiplexing log saved to %s\n' "$mux_log"

if (( tcp22_conns_before != 1 || tcp22_conns_after != 1 )); then
    printf 'Expected exactly 1 established TCP 22 connection for multiplexing.\n' >&2
    exit 1
fi

ssh -S "$control_socket" -O exit labuser@gpu-server
sleep 1
kill -INT "$tcpdump_pid" 2>/dev/null || true
wait "$tcpdump_pid"
tcpdump_pid=

editcap -F pcapng "$capture_file" "$converted_file"
mv -f -- "$converted_file" "$capture_file"

# TShark 4.0 may omit the Info label for encrypted ChaCha20 packets.
encrypted_packets=$(tshark -r "$capture_file" -Y 'tcp.port == 22 && ssh && !ssh.protocol && !ssh.message_code' -V \
    | awk '/SSH Version 2 \(encryption:/ {count++} END {print count+0}')
port_8888_packets=$(tshark -r "$capture_file" -Y 'tcp.port == 8888' -T fields -e frame.number | awk 'END {print NR+0}')
http_packets=$(tshark -r "$capture_file" -Y http -T fields -e frame.number | awk 'END {print NR+0}')

printf 'SSH encrypted packets on TCP port 22: %d\n' "$encrypted_packets"
printf 'TCP port 8888 packets on eth0: %d\n' "$port_8888_packets"
printf 'Plaintext HTTP packets on eth0: %d\n' "$http_packets"

if (( encrypted_packets == 0 || port_8888_packets != 0 || http_packets != 0 )); then
    printf 'The capture did not demonstrate the expected encrypted tunnel traffic.\n' >&2
    exit 1
fi
