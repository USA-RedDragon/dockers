ARG UPSTREAM_IMAGE=docker.io/prometheuscommunity/json-exporter:v0.8.0@sha256:3aad20d41a0b31dfaaf7ab1a091440e92a82a61ef68b76750eac0ad50a983652
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
ARG UPSTREAM_IMAGE
ARG TARGETOS TARGETARCH
WORKDIR /src
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; \
    revision=15e4a1863d8575589768d4ae0d00d2e4602c24ae; \
    git init; \
    git fetch --depth=1 https://github.com/prometheus-community/json_exporter.git "refs/tags/$version"; \
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$revision"; \
    git checkout --detach "$revision"; \
    export GOTOOLCHAIN=local CGO_ENABLED=0; \
    go get golang.org/x/net@v0.60.0; \
    go mod tidy; \
    go test -p 4 ./...; \
    GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -p 4 \
      -ldflags "-X github.com/prometheus/common/version.Version=${version#v} -X github.com/prometheus/common/version.Revision=$revision -X github.com/prometheus/common/version.Branch=HEAD -X github.com/prometheus/common/version.BuildUser=root@9a1175352e91 -X github.com/prometheus/common/version.BuildDate=20260813-08:51:12 -extldflags '-static'" \
      -o /json_exporter .

FROM ${UPSTREAM_IMAGE}
COPY --from=build /json_exporter /bin/json_exporter
