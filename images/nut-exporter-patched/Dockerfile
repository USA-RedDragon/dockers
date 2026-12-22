ARG UPSTREAM_IMAGE=ghcr.io/druggeri/nut_exporter:3.3.0@sha256:276460d141c732772f8b1fcd785a7de272473e6d39fd85c32b163efc2999cb9a
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
ARG UPSTREAM_IMAGE
ARG TARGETOS TARGETARCH
WORKDIR /src
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; \
    revision=eb9eced527388905fa24c1be21ae2c3e89b2cb9d; \
    git init; \
    git fetch --depth=1 https://github.com/DRuggeri/nut_exporter.git "refs/tags/v$version"; \
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$revision"; \
    git checkout --detach "$revision"; \
    export GOTOOLCHAIN=local CGO_ENABLED=0; \
    go mod tidy; \
    go test -p 4 ./...; \
    GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -p 4 -o /nut_exporter .

FROM ${UPSTREAM_IMAGE}
RUN apk upgrade --no-cache
COPY --from=build /nut_exporter /nut_exporter
