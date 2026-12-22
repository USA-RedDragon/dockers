# Keep the first XL 1.4 build available under the upstream tag.
VERSION=$(awk -F= '/^ARG SILO_VERSION=/ { print $2; exit }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")-r2
