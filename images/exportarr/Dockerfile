ARG UPSTREAM_IMAGE=ghcr.io/onedr0p/exportarr:v2.3.0@sha256:af535d94061cf97a52e1661945ffba78c03f9443eae7c0da1a80a5a4be56b520
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
ARG UPSTREAM_IMAGE
ARG TARGETOS TARGETARCH
WORKDIR /src
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; \
    revision=367f6031dfefeba87b88be55f5780267cb143975; \
    git init; \
    git fetch --depth=1 https://github.com/onedr0p/exportarr.git "refs/tags/$version"; \
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$revision"; \
    git checkout --detach "$revision"; \
    export GOTOOLCHAIN=local CGO_ENABLED=0; \
    go mod tidy; \
    go test -p 4 ./...; \
    GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -p 4 -a -tags netgo \
      -ldflags "-w -extldflags '-static' -X main.version=$version -X main.buildTime=2025-08-12T04:17:17.144Z -X main.revision=$revision" \
      -o /exportarr ./cmd/exportarr

FROM ${UPSTREAM_IMAGE}
COPY --from=build --chown=nonroot:nonroot /exportarr /exportarr
