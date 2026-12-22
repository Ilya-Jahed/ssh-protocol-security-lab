#!/bin/sh
set -eu

if ! grep -Eq '^172\.28\.0\.10[[:space:]]+gpu-server([[:space:]]|$)' /etc/hosts; then
    printf '\n172.28.0.10 gpu-server\n' >> /etc/hosts
fi

exec sleep infinity
