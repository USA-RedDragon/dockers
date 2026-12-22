FROM ghcr.io/tensorchord/cloudnative-vectorchord:17.11-1.1.1@sha256:bb7eb8442f76b1e74911f28585019a77022911f8cfa2ddcfb166ea6af85abd09
USER root
RUN apt-mark hold postgresql-17 postgresql-client-17 && \
    apt-get update && apt-get -y upgrade && rm -rf /var/lib/apt/lists/* && \
    apt-mark unhold postgresql-17 postgresql-client-17 && \
    /usr/bin/python3 -m pip install --no-cache-dir --no-deps --upgrade certifi==2026.10.18 pyjwt==2.14.0
USER postgres
