## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-02-12 - [Security] Enforce HTTPS for Client Base URL

**Vulnerability:** The `JulesRuby::Client` allowed insecure `http://` connections for `base_url`, potentially exposing API keys in cleartext over the network if a user accidentally configured a non-HTTPS URL.
**Learning:** Default configuration values are not enough; libraries must actively enforce secure protocols to prevent user configuration errors.
**Prevention:** Explicitly validate `base_url` to require `https://`, with a strict allowlist for local development (`localhost`, `127.0.0.1`, `[::1]`).
