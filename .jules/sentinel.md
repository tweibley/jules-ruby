## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-21 - [Security] Enforce HTTPS for API Client

**Vulnerability:** The API client allowed initialization with HTTP base URLs, potentially exposing API keys in plaintext over the network if a user (or attacker via config injection) specified a non-secure URL.
**Learning:** Default values are not enough; clients must explicitly validate security constraints like HTTPS, especially when handling credentials.
**Prevention:** Enforce HTTPS scheme in client configuration, with explicit exceptions only for loopback addresses (`localhost`, `127.0.0.1`, `::1`).
