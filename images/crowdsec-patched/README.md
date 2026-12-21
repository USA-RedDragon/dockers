# CrowdSec patched image

Temporary Alpine-based CrowdSec image with one OS-package upgrade layer to
address zlib CVE-2026-4738. It retains upstream's entrypoint and BusyBox `nc`,
which the chart uses to wait for LAPI before registering agents.

The Dockerfile pins the upstream release and digest. Renovate tracks the `FROM`
pin, and the build workflow gates the image with Grype. Deploy by immutable
digest and switch back once an upstream Alpine image scans clean.
