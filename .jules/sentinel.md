## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - [Security] Enforce HTTPS for API Clients

**Vulnerability:** The client allowed `http://` base URLs, which could expose the `X-Goog-Api-Key` header in plain text if a user accidentally configured an insecure URL.
**Learning:** Default secure configuration is insufficient if users can easily override it with insecure values. Libraries handling sensitive credentials must enforce transport security.
**Prevention:** Explicitly validate protocol schemes in client configuration, blocking non-HTTPS URLs unless they target loopback interfaces (localhost) for development.
