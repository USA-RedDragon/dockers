#!/bin/bash
VERSION=$(awk -F= '/^ARG PG_CRON_VERSION=/ { print $2; exit }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
[[ $VERSION =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || return 1
export VERSION
