# The upstream workflow builds Vue before Docker; reuse only the exact release's generated frontend assets.
FROM ghcr.io/tandoorrecipes/recipes:1.5.35@sha256:188da7487f777101c6abe996284df7966d9dd58c9b676447d5f880a5268a4393 AS frontend

# Tandoor's native Python extensions build on CI's amd64 and arm64 runners.
FROM docker.io/library/python:3.12.16-alpine3.23@sha256:9a7b46da82fe49a9118e0aa7e35ac3b831aa53ad4f4ebf3e16654732bc958a62 AS source
ARG TANDOOR_VERSION=1.5.35
ARG TANDOOR_COMMIT=cd2c4b35df6f3aafa957a02a515c0a9d0a33fe97
RUN apk add --no-cache git && \
    git clone --branch "$TANDOOR_VERSION" --depth 1 https://github.com/TandoorRecipes/recipes.git /opt/recipes && \
    test "$(git -C /opt/recipes rev-parse HEAD)" = "$TANDOOR_COMMIT"

FROM docker.io/library/python:3.12.16-alpine3.23@sha256:9a7b46da82fe49a9118e0aa7e35ac3b831aa53ad4f4ebf3e16654732bc958a62
# Keep upstream runtime metadata; the installed interpreter itself is 3.12.16.
ENV PYTHON_VERSION=3.12.8 \
    PYTHON_SHA256=c909157bb25ec114e5869124cc2a9c4a4d4c1e957ca4ff553f1edc692101154e \
    PYTHONUNBUFFERED=1 \
    DOCKER=true
EXPOSE 8080
WORKDIR /opt/recipes
COPY --from=source /opt/recipes/requirements.txt ./
RUN set -eux; \
    apk upgrade --no-cache; \
    apk add --no-cache postgresql-libs postgresql-client gettext zlib libjpeg libwebp libxml2-dev libxslt-dev openldap git xmlsec; \
    apk add --no-cache --virtual .build-deps gcc musl-dev postgresql-dev zlib-dev jpeg-dev libwebp-dev openssl-dev libffi-dev cargo openldap-dev xmlsec-dev build-base; \
    printf '%s' 'INPUT ( libldap.so )' > /usr/lib/libldap_r.so; \
    sed -i '/# Development/,$d; s/^Django==4\.2\.22$/Django==4.2.26/; s/^Pillow==11\.1\.0$/Pillow==13.0.0/; s/^pyjwt==2\.10\.1$/pyjwt==2.14.0/' requirements.txt; \
    printf '\ncertifi==2026.10.18\n' >> requirements.txt; \
    python -m venv venv; \
    venv/bin/python -m pip install --no-cache-dir --upgrade pip; \
    venv/bin/python -m pip install --no-cache-dir wheel==0.42.0 setuptools_rust==1.9.0; \
    venv/bin/python -m pip install --no-cache-dir --no-binary=lxml,xmlsec -r requirements.txt; \
    venv/bin/python -m pip check; \
    apk --purge del .build-deps; \
    venv/bin/python -c 'import lxml.etree, xmlsec'
RUN --mount=type=bind,from=source,source=/opt/recipes,target=/mnt/src \
    set -eux; \
    mv requirements.txt /tmp/tandoor-requirements.txt; \
    cp -a /mnt/src/. .; \
    mv /tmp/tandoor-requirements.txt requirements.txt; \
    venv/bin/python version.py; \
    rm -rf .git; \
    chmod +x boot.sh
COPY --from=frontend /opt/recipes/vue/webpack-stats.json /opt/recipes/vue/webpack-stats.json
COPY --from=frontend /opt/recipes/cookbook/static/vue/ /opt/recipes/cookbook/static/vue/
COPY --from=frontend /opt/recipes/cookbook/templates/sw.js /opt/recipes/cookbook/templates/sw.js
RUN --mount=type=bind,source=tests,target=/probe /opt/recipes/venv/bin/python /probe/probe.py
ENTRYPOINT ["/opt/recipes/boot.sh"]
