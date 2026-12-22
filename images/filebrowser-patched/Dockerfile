ARG UPSTREAM_IMAGE=docker.io/filebrowser/filebrowser:v2.63.23@sha256:a469ea076d4a1b4b1d86a41d130f2f536cd9da996a2b1fb39c0d7635f9d89b9a
FROM --platform=$BUILDPLATFORM node:24-bookworm-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS node
FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
ARG UPSTREAM_IMAGE
ARG TARGETOS TARGETARCH
WORKDIR /src
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; \
    revision=e8a388f840173580116f2743813d03b22286e44e; \
    git init; \
    git fetch --depth=1 https://github.com/filebrowser/filebrowser.git "refs/tags/$version"; \
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$revision"; \
    git checkout --detach "$revision"
RUN --mount=from=node,source=/usr/local,target=/opt/node \
    cd frontend && export PATH="/opt/node/bin:$PATH" && \
    corepack enable --install-directory /usr/local/bin pnpm && \
    pnpm install --frozen-lockfile && pnpm run build
RUN set -eux; \
    ref=${UPSTREAM_IMAGE%@*}; version=${ref##*:}; revision=$(git rev-parse --short=8 HEAD); \
    export GOTOOLCHAIN=local CGO_ENABLED=0; \
    go get github.com/andybalholm/brotli@v1.2.7; \
    go mod tidy; \
    go test -p 4 ./...; \
    GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -p 4 \
      -ldflags "-s -w -X github.com/filebrowser/filebrowser/v2/version.Version=${version#v} -X github.com/filebrowser/filebrowser/v2/version.CommitSHA=$revision" \
      -o /filebrowser main.go

FROM ${UPSTREAM_IMAGE}
COPY --from=build --chown=user:user /filebrowser /bin/filebrowser
