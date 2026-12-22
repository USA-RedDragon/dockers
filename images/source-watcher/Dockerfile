FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/fluxcd/source-watcher/tar.gz/06cb1109bfa7834e8403e2b543d9838e1623f85a | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -trimpath -a -o /source-watcher cmd/main.go

FROM ghcr.io/fluxcd/source-watcher:v2.2.4@sha256:86743f5a4cd4ea76b9722eb86222d56e8253e776daa0565ecb186ec68ad1d835
USER root
RUN apk upgrade --no-cache
USER 65534:65534
COPY --from=build /source-watcher /usr/local/bin/source-watcher
