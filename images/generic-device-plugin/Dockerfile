FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /work
ARG TARGETOS TARGETARCH TARGETVARIANT
# Keep the source revision and version in sync with the pinned runtime image.
RUN git init -q && git remote add origin https://github.com/squat/generic-device-plugin.git && \
    git fetch --depth=1 origin 2cc50b05d4d2f248b1b61dd4e392c51cb07e4ed1 && git checkout --detach FETCH_HEAD
RUN GOTOOLCHAIN=local go get golang.org/x/net@v0.60.0 && GOTOOLCHAIN=local go mod tidy && \
    if [ "$TARGETARCH" = arm ]; then export GOARM="${TARGETVARIANT#v}"; fi && \
    GOTOOLCHAIN=local GOOS="$TARGETOS" GOARCH="$TARGETARCH" CGO_ENABLED=0 go build -mod=readonly -trimpath \
      -ldflags="-s -w -X github.com/squat/generic-device-plugin/version.Version=2cc50b05d4d2f248b1b61dd4e392c51cb07e4ed1" \
      -o /work/generic-device-plugin .

FROM ghcr.io/squat/generic-device-plugin:latest@sha256:dc192e164c69b03f156765793a1be62ca437709ae477b27ca7d8f3dcf5021576
COPY --from=build /work/generic-device-plugin /generic-device-plugin
