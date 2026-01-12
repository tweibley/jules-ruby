## 2025-12-18 - [Security] Validate Session URLs

**Vulnerability:** The interactive CLI opened URLs from API responses using `system('open', url)` without validation, allowing execution of potentially unsafe schemes (e.g., `file://`) or arbitrary commands if the URL was maliciously crafted.
**Learning:** `system('open', ...)` on macOS treats arguments as files or URLs, and can open applications. Trusting external input (even from our own API) for system commands carries risk.
**Prevention:** Always validate URL schemes (allowlist `http`, `https`) before passing them to system commands.

## 2025-01-20 - ANSI Injection in Output Helpers

**Vulnerability:** The `JulesRuby::Prompts.rgb_color` helper was documented as stripping ANSI codes but did not implemented it, allowing ANSI escape injection if user input was passed directly.
**Learning:** Documentation/Memory alone is not verification. Helper methods must explicitly sanitize input if they claim to or if they are used with untrusted data.
**Prevention:** Added `PASTEL.strip(text.to_s)` to `rgb_color` to enforce sanitization.
