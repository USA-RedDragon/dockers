FROM jumpmind/symmetricds:3.18.5@sha256:5a1fe231a54eb0c62406dea14a654ecbf942d6ce5d9211b1665d25e59151e018

RUN apk upgrade --no-cache zlib \
    && apk add --no-cache tini

WORKDIR /opt/symmetric-ds
RUN chown -R nobody:nogroup /opt/symmetric-ds

USER nobody:nogroup

ENTRYPOINT ["/sbin/tini", "--"]
CMD ["/bin/sh", "-c", "/opt/symmetric-ds/bin/sym_service start & tail -F /opt/symmetric-ds/logs/symmetric.log"]
