FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /src
ARG SILO_VERSION=RELEASE.2026-12-16T00-00-00Z
ARG SILO_COMMIT=863e1f307ed264f79dbb4a54f49e31d99c9c9e2e
RUN git clone --depth=1 --branch "$SILO_VERSION" https://github.com/pgsty/silo.git . && \
    test "$(git rev-parse HEAD)" = "$SILO_COMMIT"
COPY patch.diff patch2.diff /build/
RUN git apply /build/patch.diff && git apply /build/patch2.diff && go mod download
ARG TARGETARCH
RUN stamp=$(printf '%s' "${SILO_VERSION#RELEASE.}" | sed 's/T\(..\)-\(..\)-/T\1:\2:/') && \
    flags=$(MINIO_RELEASE=RELEASE go run buildscripts/gen-ldflags.go "$stamp") && \
    CGO_ENABLED=0 GOARCH="$TARGETARCH" go build -p 8 -tags kqueue -trimpath -ldflags "$flags" -o /out/silo .

FROM docker.io/pgsty/silo@sha256:e4c99e238f95c277084ff4ea3d1767cda5cd53739d1405d86f5bb6cfa5022d8f
COPY --from=build /out/silo /usr/bin/silo
