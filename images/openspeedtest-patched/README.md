# openspeedtest-patched

Thin rebuild of [`docker.io/openspeedtest/latest:v2.0.9`](https://docker.io/openspeedtest/latest) to pick up Alpine package fixes, including zlib for CVE-2026-4738. The upstream app and runtime configuration are inherited unchanged.

Use `ghcr.io/usa-reddragon/openspeedtest-patched:main` with a digest pin. Return to upstream once its published image passes the fixable-Critical Grype gate.
