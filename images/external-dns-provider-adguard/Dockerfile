FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /work
ARG TARGETOS TARGETARCH TARGETVARIANT
# Keep the source revision and version in sync with the pinned runtime image.
RUN git init -q && git remote add origin https://github.com/muhlba91/external-dns-provider-adguard.git && \
    git fetch --depth=1 origin 6d5e885a1d31e746e7aa6f5afe35b5bb569ff272 && git checkout --detach FETCH_HEAD
RUN GOTOOLCHAIN=local go mod tidy && \
    if [ "$TARGETARCH" = arm ]; then export GOARM="${TARGETVARIANT#v}"; fi && \
    GOTOOLCHAIN=local GOOS="$TARGETOS" GOARCH="$TARGETARCH" CGO_ENABLED=0 go build \
      -ldflags="-X main.Version=v9.2.0 -X main.Gitsha=6d5e885" -o /work/webhook ./cmd/webhook

FROM ghcr.io/muhlba91/external-dns-provider-adguard:v9.2.0@sha256:e16a2a4a0737a386a8d92c659e6d9369e6a2c33562c48ee0d9a78ba5b7f44037
COPY --from=build --chmod=555 /work/webhook /opt/external-dns-provider-adguard/webhook
