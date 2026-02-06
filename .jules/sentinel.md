## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-02-03 - [Security] Enforce HTTPS in Client

**Vulnerability:** The API client allowed insecure HTTP connections to any host by default, exposing API keys and sensitive data to MITM attacks.
**Learning:** Default configurations in client libraries often prioritize flexibility over security. Explicit validation is needed to enforce secure defaults.
**Prevention:** Implement strict scheme validation in configuration steps. Allowlist loopback addresses for DX, but require explicit opt-in for insecure remote connections.
