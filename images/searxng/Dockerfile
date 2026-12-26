# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
ARG TARGETARCH

# Use the same distro/libc and Python ABI as SearXNG's upstream runtime.
FROM --platform=$BUILDPLATFORM docker.io/library/alpine:3.23@sha256:469c9ea410b9215eaee7976ba6c0639039b444be8e5d638f7abbada189971eb2 AS unpack
RUN apk add --no-cache zstd

FROM unpack AS python-amd64
ADD --checksum=sha256:a7de5b0d3643e74c9f5014b6fc85beb9a29898c7146b10adc93777c73425d579 https://repo-fastly.voidlinux.org/current/python3-3.14.10_1.x86_64.xbps /python.xbps

FROM unpack AS python-arm64
ADD --checksum=sha256:df38ead35e89f0faca04ab089a083cd367ca87ee4ff45e17f8ba073ecaf64561 https://repo-fastly.voidlinux.org/current/aarch64/python3-3.14.10_1.aarch64.xbps /python.xbps

# The upstream SearXNG index only supports ARM v7, not v6.
FROM unpack AS python-arm
ADD --checksum=sha256:049f0b4c5be8f1ef8ffe590344279ca777e27e810ee8d1578fee6dd8e8244d44 https://repo-fastly.voidlinux.org/current/python3-3.14.10_1.armv7l.xbps /python.xbps

FROM python-${TARGETARCH} AS python-payload
ARG TARGETARCH
ARG TARGETVARIANT
RUN set -euxo pipefail; \
    if [ "$TARGETARCH" = arm ]; then test "$TARGETVARIANT" = v7; fi; \
    mkdir /payload; \
    zstd -dc /python.xbps | tar -xf - -C /payload; \
    rm -f /payload/usr/lib/python3.14/EXTERNALLY-MANAGED

FROM docker.io/searxng/searxng:2026.11.12-de722ab1b@sha256:0b104e2e1117b0ca83a36f3ac6ecda7d9ee948ccea6ead74750a03e1b856229a
# Replace the stdlib as a unit so only the patched release's modules and bytecode remain.
RUN rm -rf /usr/lib/python3.14
COPY --from=python-payload /payload/usr/ /usr/
RUN python3 -c 'import sys; assert sys.version_info[:3] == (3, 14, 10)' \
    && python3 -m compileall -q -j 2 /usr/lib/python3.14
