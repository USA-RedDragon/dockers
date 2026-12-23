# Squallar CI runner: arc-runner plus the Rust toolchain, wasm tooling, GPU
# and audio libs, headless browsers, and the xar/autotools chain that the
# rustdar workflows (test, web, clippy, build) expect on squallar-runner-set-*.
FROM docker.io/rclone/rclone:1.76.1@sha256:62dae32d3bf7a5d665b6bdb184ae8a154f94a4ef3481de0172d9f25768166134 AS rclone

FROM ghcr.io/usa-reddragon/arc-runner:2.339.0@sha256:20e7c725df184f60dd188bb5ca84b24fe215c3dd0504747b488d4a05cd6fc62b

ARG TARGETARCH
ARG DEBIAN_FRONTEND=noninteractive

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends --no-install-suggests \
        libasound2-dev \
        libudev-dev \
        mesa-vulkan-drivers \
        xvfb \
        libxml2-dev \
        zlib1g-dev \
        libbz2-dev \
        autoconf \
        automake \
        libtool \
    && rm -rf /var/lib/apt/lists/*

# Ubuntu Noble's rclone is built with an obsolete Go toolchain.
COPY --from=rclone /usr/local/bin/rclone /usr/bin/rclone
RUN rclone version

RUN install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL --retry 5 https://packages.mozilla.org/apt/repo-signing-key.gpg \
        -o /etc/apt/keyrings/packages.mozilla.org.asc \
    && echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" \
        > /etc/apt/sources.list.d/mozilla.list \
    && printf 'Package: *\nPin: origin packages.mozilla.org\nPin-Priority: 1000\n' \
        > /etc/apt/preferences.d/mozilla \
    && apt-get update \
    && apt-get install -y --no-install-recommends --no-install-suggests firefox libavcodec60 \
    && rm -rf /var/lib/apt/lists/* \
    && firefox --version

RUN if [ "${TARGETARCH}" = "amd64" ]; then \
        set -eux; \
        curl -fsSL --retry 5 https://dl.google.com/linux/linux_signing_key.pub \
            | gpg --dearmor --batch --yes -o /etc/apt/keyrings/google-chrome.gpg; \
        echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
            > /etc/apt/sources.list.d/google-chrome.list; \
        apt-get update; \
        apt-get install -y --no-install-recommends --no-install-suggests google-chrome-stable; \
        rm -rf /var/lib/apt/lists/*; \
        ver="$(google-chrome --version | grep -oE '[0-9]+(\.[0-9]+){3}')"; \
        curl -fsSL --retry 5 -o /tmp/chromedriver.zip \
            "https://storage.googleapis.com/chrome-for-testing-public/${ver}/linux64/chromedriver-linux64.zip"; \
        unzip -q -o -j /tmp/chromedriver.zip chromedriver-linux64/chromedriver -d /usr/bin; \
        rm -f /tmp/chromedriver.zip; \
        chromedriver --version; \
    fi

USER runner

# renovate: datasource=github-tags depName=rust-lang/rustup
ARG RUSTUP_VERSION=1.29.4

# renovate: datasource=github-releases depName=rust-lang/rust
ARG RUST_VERSION=1.100.1
ARG RUST_NIGHTLY=nightly-2026-08-15

ENV RUSTUP_HOME=/home/runner/.rustup \
    CARGO_HOME=/home/runner/.cargo \
    PATH=/home/runner/.cargo/bin:${PATH}
RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64) triple=x86_64-unknown-linux-gnu ;; \
        arm64) triple=aarch64-unknown-linux-gnu ;; \
        *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    url="https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/${triple}/rustup-init"; \
    curl -fsSL --retry 5 -o /tmp/rustup-init "${url}"; \
    echo "$(curl -fsSL --retry 5 "${url}.sha256" | cut -d' ' -f1)  /tmp/rustup-init" | sha256sum -c -; \
    chmod +x /tmp/rustup-init; \
    /tmp/rustup-init -y --no-modify-path \
        --profile minimal \
        --default-toolchain "${RUST_VERSION}" \
        --component clippy,rustfmt,llvm-tools-preview \
        --target wasm32-unknown-unknown; \
    rm -f /tmp/rustup-init; \
    rustup toolchain install "${RUST_NIGHTLY}" --profile minimal \
        --component rust-src \
        --target wasm32-unknown-unknown; \
    rustup --version; \
    cargo --version

# renovate: datasource=crate depName=wasm-pack
ARG WASM_PACK_VERSION=0.15.2
# renovate: datasource=crate versioning=regex:^(?<major>0)\.(?<minor>8)\.(?<patch>\d+)$ depName=cargo-llvm-cov
ARG CARGO_LLVM_COV_VERSION=0.8.7
RUN set -eux; \
    cargo install --locked wasm-pack --version "${WASM_PACK_VERSION}"; \
    cargo install --locked cargo-llvm-cov --version "${CARGO_LLVM_COV_VERSION}"; \
    rm -rf "${CARGO_HOME}/registry" "${CARGO_HOME}/git"; \
    wasm-pack --version; \
    cargo llvm-cov --version
