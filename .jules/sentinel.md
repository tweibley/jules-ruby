## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - Enforced HTTPS for API Client

**Vulnerability:** The `JulesRuby::Client` allowed insecure HTTP connections to the API (`base_url`), which could expose the `X-Goog-Api-Key` to interception.
**Learning:** Default configuration values are not enough; explicit validation is required to prevent accidental or malicious use of insecure protocols, especially when sensitive credentials are sent in headers.
**Prevention:** Implemented strict `validate_base_url!` check in `Client#initialize` to enforce `https` scheme, with exceptions only for loopback addresses (`localhost`, `127.0.0.1`, `[::1]`) or when `JULES_ALLOW_INSECURE_HTTP` is explicitly enabled.
