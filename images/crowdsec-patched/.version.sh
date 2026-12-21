#!/bin/sh
# Keep the published version in sync with the Renovate-managed Dockerfile pin.
IFS=' ' read -r instruction upstream _ < images/crowdsec-patched/Dockerfile
if [ "$instruction" != "FROM" ]; then
    return 1
fi
release=${upstream%@*}
VERSION=${release##*:}
export VERSION
