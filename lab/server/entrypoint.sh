#!/bin/sh
set -eu

mkdir -p /run/sshd
if [ ! -f /etc/ssh/ssh_host_ed25519_key ]; then
    ssh-keygen -q -t ed25519 -N '' -f /etc/ssh/ssh_host_ed25519_key
fi

python3 -m http.server 8888 --bind 127.0.0.1 --directory /opt/internal_site &
exec /usr/sbin/sshd -D -e
