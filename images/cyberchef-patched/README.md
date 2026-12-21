# cyberchef-patched

Thin rebuild of [`ghcr.io/gchq/cyberchef:11.7.0`](https://ghcr.io/gchq/cyberchef) to pick up Alpine package fixes, including zlib for CVE-2026-4738. The upstream app and runtime configuration are inherited unchanged.

Use `ghcr.io/usa-reddragon/cyberchef-patched:main` with a digest pin. Return to upstream once its published image passes the fixable-Critical Grype gate.
