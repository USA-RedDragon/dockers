FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/longhorn/longhorn-share-manager/tar.gz/cccecb43187d19f0dc142aff1503d88cdb3273e4 | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -mod=readonly -ldflags '-X main.Version=v1.13.0 -X main.GitCommit=cccecb43187d19f0dc142aff1503d88cdb3273e4 -X main.BuildDate=2026-09-29T02:49:41+00:00 -extldflags -static -s' -o /longhorn-share-manager .

FROM docker.io/longhornio/longhorn-share-manager:v1.13.1@sha256:54a09fa3b02e19e6307ac2aaf7f6f03bd6b7ed0924efd45b8b2c7be72290ecba
RUN zypper -n ref SLE_BCI && zypper -n --no-refresh update -y -r SLE_BCI container-suseconnect && zypper clean -a
COPY --from=build /longhorn-share-manager /longhorn-share-manager
