#!/bin/bash
export PATH=/usr/sbin:/usr/bin:$PATH

[ $(id -u) -ne 0 ] && {
    echo "[x] You need to be root."
    exit 1
}

systemctl is-active --quiet docker || {
    echo "[x] You need to start docker first."
    exit 1
}

# The firewall part of this script (RESTRICTED_NET, the DOCKER-USER hook and
# the INPUT rules) moved to ufw: ufw/after.init, symlinked as /etc/ufw/after.init
# so ufw runs it on every enable/reload. Only the docker network itself is
# created here now.
docker network list | grep restricted_net >/dev/null || {
    docker network create \
        --driver bridge \
        --subnet 172.30.0.0/24 \
        --opt com.docker.network.bridge.name=restricted_net restricted_net \
        || {
            echo "[x] Failed to create the restricted_net docker network..." ; \
            exit 1 ; \
        }
}

# Create a small chain for readability (idempotent)
