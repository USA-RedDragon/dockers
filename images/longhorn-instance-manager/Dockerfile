FROM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS go
FROM registry.suse.com/bci/bci-base:15.7@sha256:a1bff75c7ab3d66c8423e3f2370838d5dbed077a4133e9f38a98d7525a630958 AS build
COPY --from=go /usr/local/go /usr/local/go
ENV PATH=/usr/local/go/bin:$PATH
ENV CGO_ENABLED=1
RUN zypper -n ref SLE_BCI && zypper -n install gcc glibc-devel-static make automake autoconf libtool gettext-tools zlib-devel zlib-devel-static awk gzip tar && zypper clean -a
WORKDIR /src/libqcow
RUN curl -fsSL https://codeload.github.com/longhorn/libqcow/tar.gz/be16287a2b9691347936be43fcffe93b8f74cf54 -o /tmp/libqcow.tar.gz && tar -xzf /tmp/libqcow.tar.gz --strip-components=1 && rm /tmp/libqcow.tar.gz \
    && autoreconf -i && ./configure && make -j4 && make install
WORKDIR /src/instance-manager
RUN curl -fsSL https://codeload.github.com/longhorn/longhorn-instance-manager/tar.gz/583914ba5eb9742a8a481a42af11a38bc19a2765 -o /tmp/instance.tar.gz && tar -xzf /tmp/instance.tar.gz --strip-components=1 && rm /tmp/instance.tar.gz \
    && go get golang.org/x/net@v0.60.0 && go mod tidy \
    && go build -mod=readonly -tags netgo -ldflags '-X main.Version=v1.13.0 -X main.GitCommit=583914ba5eb9742a8a481a42af11a38bc19a2765 -X main.BuildDate=2026-09-29T02:49:41+00:00 -linkmode external -extldflags -static' -o /out/longhorn-instance-manager .
WORKDIR /src/spdk-helper
RUN curl -fsSL https://codeload.github.com/longhorn/go-spdk-helper/tar.gz/6102449746a0f44f97d9bc538f00870b9b88faf7 -o /tmp/spdk-helper.tar.gz && tar -xzf /tmp/spdk-helper.tar.gz --strip-components=1 && rm /tmp/spdk-helper.tar.gz \
    && go build -mod=readonly -o /out/go-spdk-helper .
WORKDIR /src/probe
RUN curl -fsSL https://codeload.github.com/grpc-ecosystem/grpc-health-probe/tar.gz/82e04432a7344c01c56406a6ddf5c8b6841d5a65 -o /tmp/probe.tar.gz && tar -xzf /tmp/probe.tar.gz --strip-components=1 && rm /tmp/probe.tar.gz \
    && go get golang.org/x/net@v0.60.0 && go mod tidy \
    && CGO_ENABLED=0 go build -mod=readonly -ldflags '-w -X main.versionTag=0.4.57' -o /out/grpc_health_probe .

FROM python:3.15-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a AS uv
RUN printf '%s\n' 'uv==0.13.4 --hash=sha256:05e4332791b4d55b6dde8695b7fa6079b26991519f44760887c5dfbd5ca4fe53 --hash=sha256:7b3cdf868e5415631fe797b648c0d6945d38d388f23367bdd0b6332e80a1fcb0 --hash=sha256:e90ab42825587821096cb0d071e387468da38cfa22818c91f9c0b3c0453048e8' >/tmp/uv.txt \
    && python -m pip install --no-cache-dir --no-deps --only-binary=:all: --require-hashes --prefix=/out -r /tmp/uv.txt

FROM docker.io/longhornio/longhorn-instance-manager:v1.13.1@sha256:3525ad5b64c8de32d8d2f72a0660884140c4ea21adc0a6913f910cb7ae0475ce
RUN zypper -n ref SLE_BCI && zypper -n --no-refresh update -y -r SLE_BCI && zypper clean -a \
    && rm -rf /usr/local/lib64/python3.11/site-packages/uv /usr/local/lib64/python3.11/site-packages/uv-0.12.20.dist-info
COPY --from=build /out/longhorn-instance-manager /out/go-spdk-helper /out/grpc_health_probe /usr/local/bin/
COPY --from=uv /out/bin/uv /out/bin/uvx /usr/local/bin/
COPY --from=uv /out/lib/python3.11/site-packages/ /usr/local/lib64/python3.11/site-packages/
