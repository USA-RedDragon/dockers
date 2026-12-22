ARG UPSTREAM_IMAGE=quay.io/prometheuscommunity/smartctl-exporter:v0.15.0@sha256:a76e08dbf5db4781fefd1ed81c65ad46ae8d2849dae6b6d3acebcde2fc4e59d6
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
ARG UPSTREAM_IMAGE
ARG TARGETOS TARGETARCH
WORKDIR /src
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; \
    revision=110b8cd0a97524bcc9f5f3ac8f4ebbfeba02fdd8; \
    git init; \
    git fetch --depth=1 https://github.com/prometheus-community/smartctl_exporter.git "refs/tags/$version"; \
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$revision"; \
    git checkout --detach "$revision"; \
    export GOTOOLCHAIN=local CGO_ENABLED=0; \
    go mod tidy; \
    go test -p 4 ./...; \
    GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -p 4 \
      -ldflags "-X github.com/prometheus/common/version.Version=${version#v} -X github.com/prometheus/common/version.Revision=$revision -X github.com/prometheus/common/version.Branch=HEAD -X github.com/prometheus/common/version.BuildUser=root@ed0463ff6c24 -X github.com/prometheus/common/version.BuildDate=20261006-07:38:24 -extldflags '-static'" \
      -o /smartctl_exporter .

FROM ${UPSTREAM_IMAGE}
USER root
RUN apk upgrade --no-cache
USER nobody
COPY --from=build /smartctl_exporter /bin/smartctl_exporter
