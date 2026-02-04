## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-02-03 - [Security] Enforce HTTPS for API Client

**Vulnerability:** The `JulesRuby::Client` allowed `base_url` to be configured with `http://` scheme, potentially transmitting the API key in plaintext headers over insecure networks if misconfigured.
**Learning:** Default secure configurations (HTTPS) can be easily overridden by user input (accidental or intentional), bypassing security controls silently.
**Prevention:** Explicitly block non-HTTPS schemes for remote hosts in `JulesRuby::Client`, with a safe exemption for localhost development.
