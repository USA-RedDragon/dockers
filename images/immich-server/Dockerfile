FROM docker.io/library/node:24.22.1-trixie-slim@sha256:89c5244bc22a9bc3287d89ebc7e49b9cb5bb84cd40e6175ac3421d5a9f68b95a AS node
FROM ghcr.io/immich-app/immich-server:v2.7.5@sha256:c15bff75068effb03f4355997d03dc7e0fc58720c2b54ad6f7f10d1bc57efaa5
COPY --from=node /usr/local/bin/node /usr/local/bin/node
# Replace the installed packages in place, keeping Immich's pnpm links and native modules.
RUN --mount=type=bind,from=node,source=/usr/local/lib/node_modules/npm,target=/mnt/npm \
    set -eu; \
    apt-get update; apt-get -y upgrade; rm -rf /var/lib/apt/lists/*; \
    rm -rf /usr/local/lib/node_modules/npm; cp -a /mnt/npm /usr/local/lib/node_modules/npm; \
    fixes="$(mktemp -d)"; trap 'rm -rf "$fixes"' EXIT; \
    npm --prefix "$fixes" --cache "$fixes/cache" install --no-audit --no-fund --ignore-scripts --omit=dev --no-package-lock \
      cross-spawn@7.1.0 handlebars@4.7.10 protobufjs@7.5.5 proxy-addr@2.0.8 tar@7.5.19 uglify-js@3.19.3; \
    for pair in cross-spawn@7.0.6 handlebars@4.7.9 protobufjs@7.5.4 proxy-addr@2.0.7 tar@7.5.7; do \
      pkg="${pair%@*}"; dest="/usr/src/app/server/node_modules/.pnpm/$pair/node_modules/$pkg"; \
      test -f "$dest/package.json"; rm -rf "$dest"; cp -a "$fixes/node_modules/$pkg" "$dest"; \
    done; \
    mkdir /usr/src/app/server/node_modules/.pnpm/handlebars@4.7.9/node_modules/handlebars/node_modules; \
    cp -a "$fixes/node_modules/uglify-js" /usr/src/app/server/node_modules/.pnpm/handlebars@4.7.9/node_modules/handlebars/node_modules/; \
    npm --version
