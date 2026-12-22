# Use the upstream dashboard tag (the final FROM stage).
VERSION=$(awk '/^FROM / { split($2, image, "@"); sub(/^.*:/, "", image[1]); version=image[1] } END { print version }' "$(dirname "${BASH_SOURCE[0]}")/Dockerfile")
