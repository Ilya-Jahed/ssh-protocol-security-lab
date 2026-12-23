#!/bin/bash
set -euo pipefail

key_file=/root/.ssh/id_ed25519
pubkey_log=/captures/part2/02_auth_pubkey_verbose.log
warning_log=/captures/part2/03_mitm_warning.log
capture_file=
tcpdump_pid=
rogue_mapping_active=0

set_gpu_server_ip() {
    local address=$1

    # reset_lab.sh creates a dedicated gpu-server entry; preserve known_hosts.
    cp /etc/hosts /tmp/hosts && sed -E "s/^[[:blank:]]*172\.28\.0\.(10|30)[[:blank:]]+gpu-server[[:blank:]]*$/$address gpu-server/" \
        /tmp/hosts > /etc/hosts || return 1
    rm -f /tmp/hosts
    [[ "$(getent hosts gpu-server | awk '{print $1}')" == "$address" ]]
}

start_capture() {
    capture_file=$1
    tcpdump -i eth0 -U -w "$capture_file" 'tcp port 22' &
    tcpdump_pid=$!
    sleep 1
    kill -0 "$tcpdump_pid"
}

stop_tcpdump() {
    kill -INT "$tcpdump_pid" 2>/dev/null || true
    wait "$tcpdump_pid"
    tcpdump_pid=
}

convert_capture() {
    editcap -F pcapng "$capture_file" "${capture_file}.tmp"
    mv -f -- "${capture_file}.tmp" "$capture_file"
}

cleanup() {
    if [[ -n "$tcpdump_pid" ]]; then
        stop_tcpdump || true
    fi
    if (( rogue_mapping_active )); then
        set_gpu_server_ip 172.28.0.10 || /scripts/reset_lab.sh
    fi
    if [[ -n "$capture_file" ]]; then
        rm -f -- "${capture_file}.tmp"
    fi
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

/scripts/reset_lab.sh

printf '\nPhase A - Public key authentication\n'
install -d -m 700 /root/.ssh
if [[ ! -f "$key_file" ]]; then
    ssh-keygen -q -t ed25519 -N '' -f "$key_file"
fi
if [[ ! -f "${key_file}.pub" ]]; then
    ssh-keygen -y -f "$key_file" > "${key_file}.pub"
fi

sshpass -p labpass ssh-copy-id -i "${key_file}.pub" -o StrictHostKeyChecking=accept-new labuser@gpu-server

start_capture /captures/part2/02_auth_pubkey.pcapng
ssh -vvv -o PasswordAuthentication=no labuser@gpu-server 'echo "PublicKey Auth Success"' 2> "$pubkey_log"
sleep 1
stop_tcpdump
convert_capture

grep -F 'Server accepts key:' "$pubkey_log"
grep -F 'using "publickey"' "$pubkey_log"

printf '\nPhase B - Rogue host key detection\n'
rogue_mapping_active=1
set_gpu_server_ip 172.28.0.30

start_capture /captures/part2/03_mitm_attack.pcapng
ssh_status=0
ssh -o BatchMode=yes -o StrictHostKeyChecking=yes labuser@gpu-server 'whoami' > /dev/null 2> "$warning_log" || ssh_status=$?
sleep 1
stop_tcpdump

# Restore the legitimate hostname immediately, keeping the trusted host key.
set_gpu_server_ip 172.28.0.10
rogue_mapping_active=0
convert_capture

if (( ssh_status == 0 )); then
    printf 'Unexpected successful SSH connection to the rogue lab host.\n' >&2
    exit 1
fi
grep -F 'WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!' "$warning_log"
printf 'Host key verification rejected the connection (SSH exit %d).\n' "$ssh_status"
