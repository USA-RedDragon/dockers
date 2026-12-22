FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/fluxcd/notification-controller/tar.gz/a1dff35982bf7faf937f38ca2d5219907a6016d3 | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -trimpath -a -o /notification-controller main.go

FROM ghcr.io/fluxcd/notification-controller:v1.9.4@sha256:840f318265ee26f0d2c48a158bf7896b22aa4e998e320a18646309f0e40b15da
USER root
RUN apk upgrade --no-cache
USER 65534:65534
COPY --from=build /notification-controller /usr/local/bin/notification-controller
