FROM ghcr.io/bdd/runitor:v1.4.1-alpine@sha256:c9af2f9581126e1ba51b7a831ed4478629c9c065886bde62e49b37e7b36ee269 AS runitor

FROM ghcr.io/gabe565/moreutils:0.6.1@sha256:ae74fb352762709efdb79a67d1b51ab78d6fd04b2e39eb6d53e218674e7dc4e5 AS moreutils

FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:116c17d8c68fa18fe4d06e6701246279c4640780f2b45d91282fa33b3bc8e3b1 AS go-deps
WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY internal internal

FROM go-deps AS wrapper
ARG TARGETOS
ARG TARGETARCH
COPY cmd/restic-wrapper cmd/restic-wrapper
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -ldflags='-w -s' -trimpath ./cmd/restic-wrapper

FROM go-deps AS dumpdb
ARG TARGETOS
ARG TARGETARCH
COPY cmd/dumpdb cmd/dumpdb
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -ldflags='-w -s' -trimpath ./cmd/dumpdb

FROM go-deps AS restoredb
ARG TARGETOS
ARG TARGETARCH
COPY cmd/restoredb cmd/restoredb
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -ldflags='-w -s' -trimpath ./cmd/restoredb

FROM restic/restic:0.20.0@sha256:93999df80d4ac6cb148e82d2ef1fe6a81996f17ff535e772723538211b31555a
RUN test -f /usr/bin/restic

RUN apk add --no-cache bash postgresql-client mariadb-client mongodb-tools sqlite

COPY --from=runitor /usr/local/bin/runitor /usr/bin/runitor
COPY --from=moreutils /usr/bin/ts /usr/bin/ts
COPY --from=wrapper /app/restic-wrapper /usr/local/bin/restic
COPY --from=dumpdb /app/dumpdb /usr/bin/dumpdb
COPY --from=restoredb /app/restoredb /usr/bin/restoredb
COPY rootfs /

ENV KUBECONFIG=/.kube/config
ENV RESTIC_GROUP_BY=tags
ENV RESTIC_CACHE_DIR=/cache
