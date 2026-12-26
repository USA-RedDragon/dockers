FROM --platform=$BUILDPLATFORM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
COPY --from=tonistiigi/xx@sha256:010d4b66aed389848b0694f91c7aaee9df59a6f20be7f5d12e53663a37bd14e2 / /
ARG TARGETPLATFORM TARGETARCH
RUN xx-apt-get update && xx-apt-get install -y --no-install-recommends gcc libc6-dev && rm -rf /var/lib/apt/lists/*
WORKDIR /work
# Keep the source revision and version in sync with the pinned runtime image.
RUN git init -q && git remote add origin https://github.com/kubernetes-sigs/node-feature-discovery.git && \
    git fetch --depth=1 origin 848df700cb6438122b0ede644b4ca6bf2ac4234f && git checkout --detach FETCH_HEAD
RUN GOTOOLCHAIN=local go get golang.org/x/net@v0.60.0 && GOTOOLCHAIN=local go mod tidy && \
    xx-go --wrap && \
    if [ "$TARGETARCH" = arm64 ]; then \
      GOTOOLCHAIN=local CGO_ENABLED=1 go build -tags osusergo,netgo -o /work/nfd-worker-guard ./cmd/nfd-worker && \
      go tool nm /work/nfd-worker-guard | grep -q 'source/cpu\._Cfunc_gethwcap' && rm /work/nfd-worker-guard || exit 1; \
    fi && \
    install -d /out && for bin in nfd-master nfd-worker nfd-topology-updater nfd-gc kubectl-nfd nfd; do \
      GOTOOLCHAIN=local CGO_ENABLED=1 go build -tags osusergo,netgo \
        -ldflags="-s -w -extldflags=-static -X sigs.k8s.io/node-feature-discovery/pkg/version.version=v0.20.1 -X sigs.k8s.io/node-feature-discovery/pkg/utils/hostpath.pathPrefix=/host-" \
        -o "/out/$bin" "./cmd/$bin" || exit; \
    done

FROM registry.k8s.io/nfd/node-feature-discovery:v0.20.1@sha256:6fc5c9af9176e1acb5ce57a4a1d0c0d3eb25cd34f5bdd0efefebf0efe45a8379
COPY --from=build /out/nfd-master /out/nfd-worker /out/nfd-topology-updater /out/nfd-gc /out/kubectl-nfd /out/nfd /usr/bin/
