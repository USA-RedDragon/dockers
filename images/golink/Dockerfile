FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /work
ARG TARGETOS TARGETARCH TARGETVARIANT
# Keep the source revision in sync with the pinned runtime image.
RUN git init -q && git remote add origin https://github.com/tailscale/golink.git && \
    git fetch --depth=1 origin d55b2a3302777d7f9943863644d4c84ecacb31b7 && git checkout --detach FETCH_HEAD
RUN GOTOOLCHAIN=local go get golang.org/x/net@v0.60.0 && GOTOOLCHAIN=local go mod tidy && \
    if [ "$TARGETARCH" = arm ]; then export GOARM="${TARGETVARIANT#v}"; fi && \
    GOTOOLCHAIN=local GOOS="$TARGETOS" GOARCH="$TARGETARCH" CGO_ENABLED=0 go build -v ./cmd/golink

FROM ghcr.io/tailscale/golink:1.0.0@sha256:e629f13cf8dcf9224e26317630172b3dcf1e69a44e5902207a38d4fe9e69bb3a
COPY --from=build /work/golink /golink
