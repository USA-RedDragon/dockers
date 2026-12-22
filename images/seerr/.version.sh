# Tag the rebuild with the version from the pinned upstream Seerr image.
VERSION=$(awk -F '[:@]' '/^ARG SEERR_IMAGE=/ { print $2; exit }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
