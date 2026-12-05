FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS builder

RUN apk add --no-cache \
    iperf3

EXPOSE 5201

ENTRYPOINT [ "iperf3", "-s" ]
