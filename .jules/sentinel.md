## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - [Security] Enforce HTTPS in Client

**Vulnerability:** The Client allowed initialization with insecure HTTP `base_url`, exposing API keys and data to Man-in-the-Middle attacks.
**Learning:** Default configuration values are insufficient protection when the client allows arbitrary overrides. Explicit validation of configuration parameters is required.
**Prevention:** Enforce HTTPS scheme in `Client` configuration validation, while permitting HTTP for local loopback addresses during development.
