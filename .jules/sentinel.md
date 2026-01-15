## 2026-01-14 - Prevent Terminal Injection

**Vulnerability:** The CLI helper `rgb_color` did not sanitize input strings, allowing malicious API responses or user input to inject ANSI escape codes (e.g., reseting colors, hiding text, or spoofing status).
**Learning:** Even in CLI apps, output formatting helpers should treat input as untrusted. "Defense in depth" applies to terminal output just as it does to HTML.
**Prevention:** Sanitized all input in `JulesRuby::Prompts.rgb_color` using `Pastel#strip` before applying color codes.
