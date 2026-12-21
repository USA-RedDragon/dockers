FROM ghcr.io/usa-reddragon/kubelet:v1.37.4@sha256:a1fbe1cdd52672da5e74d4584334c553acc65d5f2fd92449dcbea480b18a62b6

RUN apt-get update \
    && apt-get -y --only-upgrade upgrade \
    && rm -rf /var/lib/apt/lists/*
