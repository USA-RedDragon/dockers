FROM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS go
FROM registry.suse.com/bci/bci-base:15.7@sha256:a1bff75c7ab3d66c8423e3f2370838d5dbed077a4133e9f38a98d7525a630958 AS build
COPY --from=go /usr/local/go /usr/local/go
ENV PATH=/usr/local/go/bin:$PATH
ENV CGO_ENABLED=1
RUN zypper -n ref SLE_BCI && zypper -n install gcc glibc-devel-static make automake autoconf libtool gettext-tools zlib-devel zlib-devel-static awk gzip tar && zypper clean -a
WORKDIR /src/libqcow
RUN curl -fsSL https://codeload.github.com/longhorn/libqcow/tar.gz/be16287a2b9691347936be43fcffe93b8f74cf54 -o /tmp/libqcow.tar.gz && tar -xzf /tmp/libqcow.tar.gz --strip-components=1 && rm /tmp/libqcow.tar.gz \
    && autoreconf -i && ./configure && make -j4 && make install
WORKDIR /src/engine
RUN curl -fsSL https://codeload.github.com/longhorn/longhorn-engine/tar.gz/1f2ac5de82fed213dd57f78619c0d170e246f4c0 -o /tmp/engine.tar.gz && tar -xzf /tmp/engine.tar.gz --strip-components=1 && rm /tmp/engine.tar.gz \
    && go get golang.org/x/net@v0.60.0 && go mod tidy \
    && go build -mod=readonly -tags netgo -ldflags '-X main.Version=v1.13.0 -X main.GitCommit=1f2ac5de82fed213dd57f78619c0d170e246f4c0 -X main.BuildDate=2026-09-29T02:47:53+00:00 -linkmode external -extldflags -static' -o /out/longhorn .
# The engine image ships this unversioned test helper from the upstream build's exact revision.
WORKDIR /src/instance-manager
RUN curl -fsSL https://codeload.github.com/longhorn/longhorn-instance-manager/tar.gz/36e45abb573a44a8b52cf4e6b571cb9147684e53 -o /tmp/instance.tar.gz && tar -xzf /tmp/instance.tar.gz --strip-components=1 && rm /tmp/instance.tar.gz \
    && go get golang.org/x/net@v0.60.0 && go mod tidy \
    && go build -mod=readonly -tags netgo -ldflags '-linkmode external -extldflags -static' -o /out/longhorn-instance-manager .
WORKDIR /src/probe
RUN curl -fsSL https://codeload.github.com/grpc-ecosystem/grpc-health-probe/tar.gz/82e04432a7344c01c56406a6ddf5c8b6841d5a65 -o /tmp/probe.tar.gz && tar -xzf /tmp/probe.tar.gz --strip-components=1 && rm /tmp/probe.tar.gz \
    && go get golang.org/x/net@v0.60.0 && go mod tidy \
    && CGO_ENABLED=0 go build -mod=readonly -ldflags '-w -X main.versionTag=0.4.57' -o /out/grpc_health_probe .

FROM docker.io/longhornio/longhorn-engine:v1.13.1@sha256:292e7aedc43c47c5a8d2625b8ec84287cce455c1d864c8a869d0a10b38d0342d
RUN zypper -n ref SLE_BCI && zypper -n --no-refresh update -y -r SLE_BCI && zypper clean -a
COPY --from=build /out/longhorn /out/longhorn-instance-manager /out/grpc_health_probe /usr/local/bin/
