## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - Enforce HTTPS in API Clients

**Vulnerability:** The API client allowed `http://` connections to remote hosts, risking API key leakage.
**Learning:** Default `Async::HTTP::Internet` behavior trusts the URL scheme provided. Explicit validation is needed to enforce security policies.
**Prevention:** Added strict validation in `JulesRuby::Client` to reject non-HTTPS URLs for remote hosts unless explicitly overridden.
