FROM ghcr.io/firecrawl/firecrawl:2.11.864@sha256:cd8aeba77b0dcd4ef844738bab7a09d21c414173e99eb99d3ac114d2710b5f77

# Runtime uses the compiled Node entrypoint, not npm or the root build cache.
RUN rm -rf /usr/local/bin/npm /usr/local/bin/npx /usr/local/lib/node_modules/npm \
    /root/.cache/node/corepack/v1/pnpm/11.4.0
