## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2026-01-20 - [Security] Enforce HTTPS in Client

**Vulnerability:** The API Client allowed initialization with insecure HTTP `base_url`, potentially exposing the API key in plain text if a user inadvertently configured an HTTP endpoint.
**Learning:** `URI` parsing alone does not enforce security policies. Libraries usually default to permissiveness. Enforcing HTTPS can break legitimate local/containerized workflows if not careful.
**Prevention:** Explicitly enforce HTTPS scheme for remote hosts in client configuration validation, but provide an escape hatch (`allow_insecure_http`) for intentional non-HTTPS usage (e.g. testing).
