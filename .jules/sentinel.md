## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - [Security] Enforce HTTPS in Client

**Vulnerability:** The API client allowed HTTP connections to remote hosts, risking API key exposure in plaintext over the network.
**Learning:** `URI.parse` is permissive and accepts schemes like `http` for any host. Explicit validation is needed to enforce security policies.
**Prevention:** Implement a `validate_base_url!` check that enforces `https` scheme for all non-local hosts (allowlisting `localhost`, `127.0.0.1`, `::1`, `[::1]`).
