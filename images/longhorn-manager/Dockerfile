FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/longhorn/longhorn-manager/tar.gz/20d9c0790312b45aafd5668674e73dbf2eba1832 | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -mod=readonly -ldflags '-X github.com/longhorn/longhorn-manager/meta.Version=v1.13.0 -X github.com/longhorn/longhorn-manager/meta.GitCommit=20d9c0790312b45aafd5668674e73dbf2eba1832 -X github.com/longhorn/longhorn-manager/meta.BuildDate=2026-09-29T03:01:23+00:00 -extldflags -static -s' -o /longhorn-manager .

FROM docker.io/longhornio/longhorn-manager:v1.13.0@sha256:7372f3c59239e9a67c0017b3af32fabdf08c4dcc0631140161da9a47e3b142f0
RUN zypper -n ref SLE_BCI && zypper -n --no-refresh update -y -r SLE_BCI && zypper clean -a
COPY --from=build /longhorn-manager /usr/local/sbin/longhorn-manager
