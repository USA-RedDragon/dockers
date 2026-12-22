ARG UPSTREAM_IMAGE=docker.io/armsnyder/a2s-exporter:v0.4.0@sha256:76c98734c8e56f056d8f5f090601b3b8320a297c4e6f4acadbb153ffe219aaef
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
ARG UPSTREAM_IMAGE
ARG TARGETOS TARGETARCH
WORKDIR /src
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; \
    revision=ea9f848b789e711bca32f723c553030188f5001c; \
    git init; \
    git fetch --depth=1 https://github.com/armsnyder/a2s-exporter.git "refs/tags/$version"; \
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$revision"; \
    git checkout --detach "$revision"; \
    export GOTOOLCHAIN=local CGO_ENABLED=0; \
    go mod tidy; \
    go test -p 4 ./...; \
    GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -p 4 -ldflags "-w -s -X 'main.buildVersion=$version'" -o /a2s-exporter .

FROM ${UPSTREAM_IMAGE}
COPY --from=build /a2s-exporter /bin/a2s-exporter
