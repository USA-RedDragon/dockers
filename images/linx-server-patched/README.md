# linx-server-patched

Thin rebuild of [`ghcr.io/gabe565/linx-server:beta`](https://ghcr.io/gabe565/linx-server) to pick up Alpine package fixes, including zlib for CVE-2026-4738. The upstream app and runtime configuration are inherited unchanged.

Use `ghcr.io/usa-reddragon/linx-server-patched:main` with a digest pin. Return to upstream once its published image passes the fixable-Critical Grype gate.
