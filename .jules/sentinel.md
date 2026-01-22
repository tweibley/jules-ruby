## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-21 - [Secure by Default: HTTPS Enforcement]

**Vulnerability:** The client allowed non-HTTPS `base_url` configurations, potentially exposing API keys in plaintext if a user inadvertently or maliciously configured an insecure endpoint.
**Learning:** `validate_configuration!` only checked for API key presence but validated nothing about the transport security, assuming the default URL was always used.
**Prevention:** Enforce HTTPS scheme for `base_url` at the client initialization level, while allowing localhost exceptions for development.
