#!/bin/bash
# =============================================================================
# Part 3: SSH Local Port Forwarding (-L) & Channel Multiplexing (PROTOCOL.mux)
# =============================================================================
set -euo pipefail

# Load helper functions (paths, cleanup traps, log formatter, tshark checks)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/part3_helpers.sh"
init_part3_env

# --- [1] Reset lab & register host key (TOFU) ---
section "Setup: Reset lab & register host key (TOFU)"
/scripts/reset_lab.sh
sshpass -p labpass ssh -o StrictHostKeyChecking=accept-new labuser@gpu-server true
printf '[OK] Host key registered in known_hosts.\n'

# --- [2] Test 1: Direct access to port 8888 (expected: Connection refused) ---
section "Test 1: Direct access to port 8888 (expected: refused)"
direct_status=0
direct_result=$(curl -sS --max-time 3 -v http://gpu-server:8888 2>&1) || direct_status=$?
printf '%s\n' "$direct_result"
if (( direct_status != 7 )) || [[ "$direct_result" != *'Connection refused'* ]]; then
    printf '[FAIL] Expected a direct TCP connection refusal on port 8888.\n' >&2
    exit 1
fi
printf '[PASS] Direct access refused (curl exit %d).\n' "$direct_status"

# --- [3] Test 2: Capture on eth0 & SSH Local Port Forwarding (-L) ---
section "Test 2: SSH local port forwarding (-L 8888:127.0.0.1:8888)"
tcpdump -i eth0 -U -w "$capture_file" 'tcp port 22 or tcp port 8888' &
tcpdump_pid=$!
sleep 1
kill -0 "$tcpdump_pid"
printf '[OK] Packet capture started on eth0 -> %s\n' "$capture_file"

: > "$mux_log"
# -f background | -N no command | -L local forward | -M master | -S socket | -v/-E log
sshpass -p labpass ssh -f -N -L 8888:127.0.0.1:8888 -o StrictHostKeyChecking=accept-new \
    -o ExitOnForwardFailure=yes -M -S "$control_socket" -v -E "$mux_log" labuser@gpu-server
sleep 1
printf '[OK] SSH master tunnel active (socket: %s)\n' "$control_socket"

# Channel 3 (direct-tcpip): access server's loopback dashboard through the tunnel
curl -sS --max-time 5 http://127.0.0.1:8888 -o "$response_file"
dashboard_line=$(grep -F 'Internal Lab Dashboard (127.0.0.1:8888)' "$response_file")
printf '[PASS] Tunneled HTTP response: %s\n' "$dashboard_line"

# --- [4] Test 3: Channel Multiplexing over ONE TCP 22 connection ---
section "Test 3: Channel multiplexing over one TCP 22 connection"
{
    printf '\n=== [10] Control socket metadata ===\n'
    ls -la "$tunnel_dir"
    ssh -S "$control_socket" -O check labuser@gpu-server
    printf '\n=== [11] Second channel (session) verbose log ===\n'
} >> "$mux_log" 2>&1

tcp22_conns_before=$(ss -Htn state established dst 172.28.0.10 dport = :22 | awk 'END {print NR+0}')
printf '  %-42s %d\n' "TCP 22 connections BEFORE 2nd channel:" "$tcp22_conns_before"

# Channel 4 (session): reuse the SAME control socket & TCP 22 connection
mux_output=$(ssh -v -S "$control_socket" labuser@gpu-server 'whoami && hostname' 2>> "$mux_log")
printf '  %-42s %s\n' "2nd channel output (whoami && hostname):" "$(printf '%s' "$mux_output" | paste -sd ', ' -)"

tcp22_conns_after=$(ss -Htn state established dst 172.28.0.10 dport = :22 | awk 'END {print NR+0}')
printf '  %-42s %d\n' "TCP 22 connections AFTER 2nd channel:" "$tcp22_conns_after"

if (( tcp22_conns_before != 1 || tcp22_conns_after != 1 )); then
    printf '[FAIL] Expected exactly 1 established TCP 22 connection for multiplexing.\n' >&2
    exit 1
fi
printf '[PASS] Both channels shared 1 TCP 22 connection.\n'

# --- [5] Close tunnel, format mux log & verify capture ---
section "Summary: Close tunnel, format log & verify capture"
ssh -S "$control_socket" -O exit labuser@gpu-server
sleep 1
format_mux_log
printf '[OK] Formatted verbose log -> %s\n' "$mux_log"
stop_tcpdump
verify_capture
