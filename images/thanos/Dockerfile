FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /work
ARG TARGETOS TARGETARCH
# Keep the source revision and version in sync with the pinned runtime image.
RUN git init -q && git remote add origin https://github.com/thanos-io/thanos.git && \
    git fetch --depth=1 origin 4f05efeeadbacdc6552d68ef0850b40317109b4f && git checkout --detach FETCH_HEAD
RUN GOTOOLCHAIN=local go get golang.org/x/net@v0.60.0 github.com/grpc-ecosystem/grpc-gateway/v2@v2.29.0 && GOTOOLCHAIN=local go mod tidy && \
    GOTOOLCHAIN=local GOOS="$TARGETOS" GOARCH="$TARGETARCH" CGO_ENABLED=0 go build -tags=netgo,slicelabels \
      -ldflags="-X github.com/prometheus/common/version.Version=0.42.5 -X github.com/prometheus/common/version.Revision=4f05efeeadbacdc6552d68ef0850b40317109b4f -X github.com/prometheus/common/version.Branch=HEAD -extldflags=-static" \
      -o /work/thanos ./cmd/thanos

FROM quay.io/thanos/thanos:v0.42.5@sha256:0a546b98a8dd47735456ab389983675ee363d68127e334937a9fceeea10da5e7
COPY --from=build --chown=1001:1001 /work/thanos /bin/thanos
