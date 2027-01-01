FROM ghcr.io/firecrawl/playwright-service:sha-2728749372ee@sha256:937fd57c1f093a2117d40ce0493bee4c9743ecc37f79564653b67425750903d6

USER root
# Keep Corepack and pnpm for the upstream entrypoint; drop only root's build cache.
RUN rm -rf /usr/local/bin/npm /usr/local/bin/npx /usr/local/lib/node_modules/npm \
    /root/.cache/node/corepack/v1/pnpm/11.4.0
USER node
