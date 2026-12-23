FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/kubernetes-csi/external-resizer/tar.gz/32c003dbad0ec50d449b69cdddc5a7ba07a80cb8 | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 github.com/grpc-ecosystem/grpc-gateway/v2@v2.29.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -mod=readonly -a -ldflags '-X main.version=v2.2.1 -extldflags "-static"' -o /csi-resizer ./cmd/csi-resizer

FROM docker.io/longhornio/csi-resizer:v2.2.1@sha256:63d0aef25114d4a682b25afa6d9623a3cfcc19aca910269124408476bbe2c6fd
COPY --from=build /csi-resizer /csi-resizer
