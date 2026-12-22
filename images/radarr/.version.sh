# Use the upstream tag for the patched image.
VERSION=$(awk '/^FROM / { split($2, image, "@"); sub(/^.*:/, "", image[1]); print image[1]; exit }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
