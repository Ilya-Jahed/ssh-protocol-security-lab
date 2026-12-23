#!/bin/bash
set -euo pipefail

# Docker mounts /etc/hosts directly, so rewrite it without replacing the inode.
cp /etc/hosts /tmp/hosts && sed -E '
    /^[[:blank:]]*#/b
    /[[:blank:]]gpu-server([[:blank:]]|$)/ {
        :remove_gpu_server
        s/^([^#]*[[:blank:]])gpu-server([[:blank:]]|$)/\1\2/
        t remove_gpu_server
        /^[[:blank:]]*[^[:blank:]#]+[[:blank:]]*(#.*)?$/d
    }
' /tmp/hosts > /etc/hosts || exit 1
printf '172.28.0.10 gpu-server\n' >> /etc/hosts
rm -f /tmp/hosts

rm -f /root/.ssh/known_hosts

# The slim client may not have pkill; use Bash and /proc to find SSH clients.
for process in /proc/[0-9]*/comm; do
    if IFS= read -r name 2>/dev/null < "$process" && [[ "$name" == ssh ]]; then
        pid=${process#/proc/}
        pid=${pid%/comm}
        kill -TERM "$pid" 2>/dev/null || true
    fi
done
