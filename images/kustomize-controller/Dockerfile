FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS build
WORKDIR /src
RUN wget -qO- https://codeload.github.com/fluxcd/kustomize-controller/tar.gz/060e0d8dbc257a11cf49b9e626b63284dc385870 | tar -xz --strip-components=1
RUN go get golang.org/x/net@v0.60.0 && go mod tidy
ARG TARGETARCH
RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -trimpath -a -o /kustomize-controller main.go

FROM ghcr.io/fluxcd/kustomize-controller:v1.9.6@sha256:2ebeaa341da77d52b6abbbba5efcee0450d47f8b42f0e6f33b08f9020262d606
USER root
RUN apk upgrade --no-cache
USER 65534:65534
COPY --from=build /kustomize-controller /usr/local/bin/kustomize-controller