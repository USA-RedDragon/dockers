FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /src
ARG SILO_VERSION=RELEASE.2026-12-26T00-00-00Z
ARG SILO_COMMIT=a5b4d63c3efe730caec33d0293b0bcc2d9197385
RUN git clone --depth=1 --branch "$SILO_VERSION" https://github.com/pgsty/silo.git . && \
    test "$(git rev-parse HEAD)" = "$SILO_COMMIT"
COPY patch.diff patch2.diff /build/
RUN git apply /build/patch.diff && git apply /build/patch2.diff && go mod download
ARG TARGETARCH
RUN stamp=$(printf '%s' "${SILO_VERSION#RELEASE.}" | sed 's/T\(..\)-\(..\)-/T\1:\2:/') && \
    flags=$(MINIO_RELEASE=RELEASE go run buildscripts/gen-ldflags.go "$stamp") && \
    CGO_ENABLED=0 GOARCH="$TARGETARCH" go build -p 8 -tags kqueue -trimpath -ldflags "$flags" -o /out/silo .

FROM docker.io/pgsty/silo@sha256:8e9482e9d4f6164cfeff8c6a7d4cc220445ffd22c33befdd5f9f7688d356b0dd
COPY --from=build /out/silo /usr/bin/silo
