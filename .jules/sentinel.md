## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-21 - [Security] Enforce HTTPS for API

**Vulnerability:** The client allowed unencrypted HTTP connections (`http://`) for the `base_url`, potentially exposing the API key in cleartext if a user misconfigured the URL or was victim of a MitM attack downgrading the connection.
**Learning:** Default values (`https://`) are insufficient protection; explicit validation is required to prevent insecure overrides.
**Prevention:** Enforce HTTPS scheme in client configuration validation, with explicit exceptions only for local development (`localhost`, `127.0.0.1`) or via an explicit environment variable override.
