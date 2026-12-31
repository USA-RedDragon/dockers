FROM jacob.pub/ghcr.io/cloudnative-pg/postgresql:18.7-system-bookworm@sha256:b4a8ce358648eddb037a62e9be3e9f6c0405e03259b8dfa77f971add775700c5 AS build
USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates git postgresql-server-dev-18 && rm -rf /var/lib/apt/lists/*
WORKDIR /src
ARG PG_CRON_VERSION=v1.6.8
ARG PG_CRON_COMMIT=5cedfa472ccc83567aa23ec645925ed8489a7797
RUN git clone --depth=1 --branch "$PG_CRON_VERSION" https://github.com/citusdata/pg_cron.git . && \
    test "$(git rev-parse HEAD)" = "$PG_CRON_COMMIT" && \
    make -j2 PG_CONFIG=/usr/lib/postgresql/18/bin/pg_config with_llvm=no && \
    make install PG_CONFIG=/usr/lib/postgresql/18/bin/pg_config with_llvm=no

# CloudNativePG mounts the extension volume read-only under /extensions/pg-cron.
FROM scratch
COPY --from=build /usr/lib/postgresql/18/lib/pg_cron.so /lib/
COPY --from=build /usr/share/postgresql/18/extension/pg_cron* /share/extension/
COPY --from=build /src/LICENSE /share/doc/pg_cron/LICENSE
USER 65532:65532
