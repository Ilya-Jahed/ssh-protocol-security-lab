FROM debian:bookworm-slim

ARG DEBIAN_MIRROR=http://ftp.de.debian.org/debian

RUN --mount=type=cache,id=ssh-lab-apt-lists,target=/var/lib/apt/lists,sharing=locked \
    --mount=type=cache,id=ssh-lab-apt-cache,target=/var/cache/apt,sharing=locked \
    sed -i "s|http://deb.debian.org/debian$|${DEBIAN_MIRROR}|" /etc/apt/sources.list.d/debian.sources \
    && mv /etc/apt/apt.conf.d/docker-clean /tmp/docker-clean \
    && apt-get -o Acquire::http::Timeout=180 -o Acquire::Retries=4 update \
    && DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::http::Timeout=600 -o Acquire::Retries=4 install -y --no-install-recommends \
        openssh-client sshpass tcpdump tshark curl iputils-ping netcat-openbsd \
        iproute2 ca-certificates \
    && mv /tmp/docker-clean /etc/apt/apt.conf.d/docker-clean

COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
