# Publish under the exact upstream release tag.
VERSION=$(awk -F= '/^ARG SILO_VERSION=/ { print $2; exit }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
