FROM docker.io/library/python:3.12.16-slim-trixie@sha256:d348349087e79cfc52b4a3eda389c62ff9cee8f71f01cafb9e0f4e3e7eb70c14 AS runtime
COPY requirements.txt /opt/aim-requirements.txt
RUN apt-get update && apt-get -y --only-upgrade upgrade && rm -rf /var/lib/apt/lists/* \
    && python -m pip install --no-cache-dir --only-binary=:all: --no-binary=aim-ui -r /opt/aim-requirements.txt \
    && python -m pip check \
    && rm /opt/aim-requirements.txt

# Keep the upstream image ENV contract; use python --version for the rebuilt runtime.
FROM scratch
COPY --from=runtime / /
ENV PATH=/usr/local/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    LANG=C.UTF-8 \
    GPG_KEY=E3FF2839C048B25C084DEBE9B26995E310250568 \
    PYTHON_VERSION=3.9.10 \
    PYTHON_PIP_VERSION=21.2.4 \
    PYTHON_SETUPTOOLS_VERSION=58.1.0 \
    PYTHON_GET_PIP_URL=https://github.com/pypa/get-pip/raw/38e54e5de07c66e875c11a1ebbdb938854625dd8/public/get-pip.py \
    PYTHON_GET_PIP_SHA256=e235c437e5c7d7524fbce3880ca39b917a73dc565e0c813465b7a7a329bb279a
WORKDIR /opt/aim
ENTRYPOINT ["aim"]
CMD ["up"]