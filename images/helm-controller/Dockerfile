FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/fluxcd/helm-controller/tar.gz/37dce43a9bc5c89f99a44f8a6ea11f05a84f86b8 | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -trimpath -a -o /helm-controller main.go

FROM ghcr.io/fluxcd/helm-controller:v1.6.5@sha256:0d52fff5c4d476277b8fcb6beb9041e269adb5db943fe69f5a806ea0c92b1511
USER root
RUN apk upgrade --no-cache
USER 65534:65534
COPY --from=build /helm-controller /usr/local/bin/helm-controller