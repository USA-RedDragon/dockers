# Use the SearXNG tag from the final, upstream app stage.
VERSION=$(awk '/^FROM docker\.io\/searxng\/searxng:/ { split($2, image, "@"); sub(/^.*:/, "", image[1]); print image[1]; exit }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
