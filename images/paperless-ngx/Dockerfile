FROM docker.io/library/python:3.14.10-slim-trixie@sha256:f57c4c23b985d95deea5bc5249e2f9c8a512b4cc9d5d3fd31900cbd2f5f0a604 AS python
FROM ghcr.io/paperless-ngx/paperless-ngx:3.4.2@sha256:d704e84f88300eb6ab001ab15720a2330ff99169cf9f94d6b8fcc44b63a84c84
# Preserve the installed application packages; replace only the same-minor CPython runtime.
RUN --mount=type=bind,from=python,source=/usr/local,target=/mnt/python \
    set -eu; \
    apt-get update; apt-get -y upgrade; rm -rf /var/lib/apt/lists/*; \
    cp -a /mnt/python/bin/python3.14 /usr/local/bin/; \
    cp -a /mnt/python/lib/libpython*.so* /usr/local/lib/; \
    find /usr/local/lib/python3.14 -mindepth 1 -maxdepth 1 ! -name site-packages -exec rm -rf {} +; \
    find /mnt/python/lib/python3.14 -mindepth 1 -maxdepth 1 ! -name site-packages -exec cp -a -t /usr/local/lib/python3.14/ {} +; \
    python -m pip install --no-cache-dir --no-deps --upgrade django==5.2.20 nltk==3.10.4
