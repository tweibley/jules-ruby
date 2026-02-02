## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-02-01 - [Security] Enforce HTTPS in Client

**Vulnerability:** The client allowed insecure HTTP connections to remote hosts, exposing API keys and data to Man-in-the-Middle (MITM) attacks.
**Learning:** Default configurations in API clients often prioritize ease of use (allowing any URL) over security, but this can leave users vulnerable by default.
**Prevention:** Enforce HTTPS by default for all remote connections. Provide explicit opt-out mechanisms (like `JULES_ALLOW_INSECURE_HTTP`) for development or special internal networks.
