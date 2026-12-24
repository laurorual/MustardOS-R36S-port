# SPDX-License-Identifier: MIT
# MIPS cross compiler for OpenBIOS (build-openbios.sh); tools only
FROM docker.io/library/debian:12
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends make g++-mipsel-linux-gnu \
    && rm -rf /var/lib/apt/lists/*
