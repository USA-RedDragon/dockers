# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183

ARG SEERR_IMAGE=ghcr.io/seerr-team/seerr:v3.5.1@sha256:d8fab675b55ad293ded98fd71efcfd46054cbad9746534ae1cc4794a88c0b3be
ARG NODE_IMAGE=node:22.23.4-alpine3.23@sha256:206878a60dc7014193f418ab9259b6110c15fbd514b3044a267be706509944e4

# v3.5.1, matching the parent image's OCI revision. No app source changes.
FROM --platform=$BUILDPLATFORM ${NODE_IMAGE} AS source
WORKDIR /app
ADD https://github.com/seerr-team/seerr.git#564bfb08b54caa374bddaf820abfd226e5e69151 /app/
COPY dependencies.patch replace-next-bundles.mjs /tmp/
RUN apk add --no-cache patch \
    && patch -p1 < /tmp/dependencies.patch

# Next's generated browser and server JavaScript is architecture-independent.
FROM source AS build
ENV COMMIT_TAG=564bfb08b54caa374bddaf820abfd226e5e69151
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 NEXT_TELEMETRY_DISABLED=1
RUN apk add --no-cache python3 make g++
RUN --mount=type=cache,id=seerr-pnpm,target=/pnpm/store \
    corepack enable \
    && CI=true CYPRESS_INSTALL_BINARY=0 pnpm install --frozen-lockfile --store-dir=/pnpm/store \
    && node /tmp/replace-next-bundles.mjs \
    && pnpm build \
    && rm -rf .next/cache

# Keep the target-platform native bindings and the upstream pnpm symlink layout.
FROM ${NODE_IMAGE} AS prod-deps
WORKDIR /app
COPY --from=source /app/ ./
COPY --from=source /tmp/replace-next-bundles.mjs /tmp/
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 NEXT_TELEMETRY_DISABLED=1
RUN apk add --no-cache python3 make g++
RUN --mount=type=cache,id=seerr-pnpm,target=/pnpm/store \
    corepack enable \
    && CI=true pnpm install --prod --frozen-lockfile --store-dir=/pnpm/store \
    && node /tmp/replace-next-bundles.mjs \
    && find node_modules/.pnpm -maxdepth 1 -type d -name '*linux-x64-gnu@*' -exec rm -rf {} + \
    && find node_modules/.pnpm -type d \( \
        -path '*ace-builds/src-noconflict' -o -path '*ace-builds/src' -o -path '*ace-builds/src-min' \
        -o -path '*country-flag-icons/react' -o -path '*country-flag-icons/string' \
        -o -path '*country-flag-icons/1x1' -o -path '*@heroicons/react/16' \
    \) -exec rm -rf {} +

FROM ${SEERR_IMAGE} AS runtime
USER root
RUN --mount=type=bind,from=build,source=/app,target=/rebuilt \
    --mount=type=bind,from=prod-deps,source=/app,target=/prod \
    apk upgrade --no-cache zlib \
    && rm -rf node_modules .next dist \
    && cp -a /prod/node_modules /prod/package.json /prod/pnpm-lock.yaml /rebuilt/.next /rebuilt/dist . \
    && chown -hR node:node node_modules package.json pnpm-lock.yaml .next dist \
    && npm_modules=/usr/local/lib/node_modules/npm/node_modules \
    && test "$(node -p "require('$npm_modules/cross-spawn/package.json').version")" = 7.0.6 \
    && mv "$npm_modules/cross-spawn/node_modules" /tmp/npm-cross-spawn-deps \
    && rm -rf "$npm_modules/cross-spawn" \
    && cp -a /prod/node_modules/.pnpm/cross-spawn@7.1.0/node_modules/cross-spawn "$npm_modules/cross-spawn" \
    && mv /tmp/npm-cross-spawn-deps "$npm_modules/cross-spawn/node_modules" \
    && node -e 'const spawn = require("/usr/local/lib/node_modules/npm/node_modules/cross-spawn"); if (spawn.sync("node", ["--version"]).status !== 0) process.exit(1)'
USER node:node
