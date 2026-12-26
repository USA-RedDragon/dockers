# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
FROM docker.io/library/python:3.12.16-slim-bookworm@sha256:632b142d1919e68b62ff253ce73cec78dc0ea7ae7809f096f50e36311ac3d0b2 AS python
FROM ghcr.io/optuna/optuna-dashboard:v0.21.0@sha256:b64bd33154185814d76aaab52ac175f2d409af79ba5b476a6df1af3b97a3b254
RUN --mount=type=bind,from=python,source=/usr/local,target=/mnt/python,ro \
    apt-get update && apt-get -y --only-upgrade upgrade && rm -rf /var/lib/apt/lists/* \
    && mv /usr/local/lib/python3.12/site-packages /usr/local/lib/optuna-site-packages \
    && rm -rf /usr/local/lib/python3.12 \
    && cp -a /mnt/python/lib/python3.12 /usr/local/lib/python3.12 \
    && rm -rf /usr/local/lib/python3.12/site-packages \
    && mv /usr/local/lib/optuna-site-packages /usr/local/lib/python3.12/site-packages \
    && cp -a /mnt/python/lib/libpython3.12* /usr/local/lib/ \
    && cp -a /mnt/python/bin/python3.12 /usr/local/bin/python3.12 \
    && python3 -c 'import ssl, sqlite3, optuna, optuna_dashboard, psycopg2; assert __import__("sys").version_info[:3] == (3, 12, 16)'
