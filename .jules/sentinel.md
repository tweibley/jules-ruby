## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - [Security] Enforce HTTPS for API Client

**Vulnerability:** The `JulesRuby::Client` allowed initialization with insecure HTTP `base_url` for remote hosts, potentially exposing the `X-Goog-Api-Key` to Man-in-the-Middle attacks.
**Learning:** `URI.parse` handles any scheme, and relying on configuration validity without checking protocol security is insufficient for API clients.
**Prevention:** Explicitly validate URL schemes for sensitive connections and enforce HTTPS for non-loopback addresses.
