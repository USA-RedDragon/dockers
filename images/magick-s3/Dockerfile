FROM alpine:3.25.1@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

RUN apk add --no-cache \
    aws-cli \
    coreutils \
    curl \
    imagemagick \
    jq \
    netpbm \
    tzdata

USER nobody:nogroup
WORKDIR /home/nobody
