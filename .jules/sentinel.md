## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-02-05 - Enforce HTTPS for API Client

**Vulnerability:** The API client allowed insecure HTTP connections to any host, potentially exposing API keys and data to MITM attacks.
**Learning:** Default configurations often prioritize flexibility over security. Explicit validation is needed to enforce transport security.
**Prevention:** Added `validate_base_url!` to enforce HTTPS for non-local hosts, with an environment variable escape hatch (`JULES_ALLOW_INSECURE_HTTP`) for internal testing.
