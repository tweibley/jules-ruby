## 2025-12-18 - Better API Error Messages

**Learning:** Users were receiving generic "Bad request" or "Server error" messages even when the API provided specific error details in the JSON body. This forced users to inspect exception objects to find the root cause.
**Action:** Updated `Client#handle_response` to parse and bubble up specific error messages from the API response (e.g., `error.message` in JSON), significantly improving debuggability.

## 2026-01-16 - Actionable Configuration Errors

**Learning:** Missing configuration (like API keys) often halts execution with dry error messages. Adding actionable "Tips" with links and commands directly in the CLI error output helps users self-correct immediately without searching documentation.
**Action:** Enhance CLI error handling to detect `ConfigurationError` and provide specific guidance (e.g., URL to get key, export command) with visual emphasis (colors).
