## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2025-01-20 - Enforcing HTTPS in Client

**Vulnerability:** The client allowed `http://` schemes for `base_url` without restriction, potentially exposing API keys if a user misconfigured the URL.
**Learning:** Default configurations are often secure, but explicit validation is needed to prevent misconfiguration or downgrade attacks.
**Prevention:** Added explicit scheme validation in `JulesRuby::Client`, enforcing `https://` for all remote hosts while allowing `http://` for local development.
