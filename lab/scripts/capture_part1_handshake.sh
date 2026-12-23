#!/bin/bash
set -euo pipefail

capture_file=/captures/part1/01_normal_handshake.pcapng

/scripts/reset_lab.sh

tcpdump -i eth0 -U -w "$capture_file" 'tcp port 22' &
tcpdump_pid=$!

stop_tcpdump() {
    kill -INT "$tcpdump_pid" 2>/dev/null || true
    wait "$tcpdump_pid"
}

trap 'stop_tcpdump || true' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

sleep 1
kill -0 "$tcpdump_pid"
sshpass -p labpass ssh -o StrictHostKeyChecking=accept-new labuser@gpu-server 'whoami && hostname && uname -a'
sleep 1

stop_tcpdump
trap - EXIT INT TERM

# tcpdump writes classic pcap, so convert the finished file to pcapng.
converted_file="${capture_file}.tmp"
trap 'rm -f -- "$converted_file"' EXIT
editcap -F pcapng "$capture_file" "$converted_file"
mv -f -- "$converted_file" "$capture_file"
trap - EXIT

tshark -r "$capture_file" -Y ssh

# TShark 4.0 can leave the Info column blank for encrypted ChaCha20 packets.
printf '\nEncrypted packet verification (SSH protocol details):\n'
tshark -r "$capture_file" -Y 'ssh && !ssh.protocol && !ssh.message_code' -V | awk '
    /^Frame [0-9]+:/ { frame = $2 }
    /^[[:space:]]+SSH Version 2 \(encryption:/ && !printed {
        printf "Frame %s %s\n", frame, $0
        printed = 1
    }
'
